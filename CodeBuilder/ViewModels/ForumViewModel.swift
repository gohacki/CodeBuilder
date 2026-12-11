//
//  ForumViewModel.swift
//  CodeBuilder
//
//  Created by Miro Gohacki on 11/17/24.
//

import Foundation
import FirebaseFirestore
import Observation
import os

@Observable
@MainActor
final class ForumViewModel {
    private(set) var posts: [Post] = []
    var errorMessage: String? // shown in an alert by ForumView

    private var db: Firestore { Firestore.firestore() }
    @ObservationIgnored private var postsListener: ListenerRegistration?
    @ObservationIgnored private var replyListeners: [String: ListenerRegistration] = [:] // keyed by post ID

    // MARK: - Listening

    /// Listens to the forum only while someone is signed in.
    func userDidChange(to userID: String?) {
        if userID == nil {
            stopListening()
        } else {
            startListening()
        }
    }

    private func startListening() {
        guard postsListener == nil else { return }
        postsListener = db.collection("posts")
            .order(by: "timestamp", descending: true)
            .addSnapshotListener { [weak self] querySnapshot, error in
                // Firestore delivers snapshot callbacks on the main queue by default.
                MainActor.assumeIsolated {
                    self?.handlePostsSnapshot(querySnapshot, error: error)
                }
            }
    }

    private func stopListening() {
        postsListener?.remove()
        postsListener = nil
        for listener in replyListeners.values {
            listener.remove()
        }
        replyListeners.removeAll()
        posts = []
    }

    private func handlePostsSnapshot(_ querySnapshot: QuerySnapshot?, error: Error?) {
        if let error {
            report("Failed to fetch posts", error)
            return
        }

        // Keep replies already loaded for posts that are still present.
        let existingReplies = Dictionary(
            posts.compactMap { post in post.id.map { ($0, post.replies) } },
            uniquingKeysWith: { first, _ in first }
        )

        posts = querySnapshot?.documents.compactMap { doc in
            do {
                var post = try doc.data(as: Post.self)
                post.id = doc.documentID
                post.replies = existingReplies[doc.documentID] ?? []
                return post
            } catch {
                Logger.app.error("Error decoding post: \(error.localizedDescription)")
                return nil
            }
        } ?? []

        updateReplyListeners()
    }

    /// Adds listeners for new posts and removes those for deleted posts, leaving the rest running.
    private func updateReplyListeners() {
        let currentIDs = Set(posts.compactMap(\.id))

        for (postID, listener) in replyListeners where !currentIDs.contains(postID) {
            listener.remove()
            replyListeners[postID] = nil
        }

        for postID in currentIDs where replyListeners[postID] == nil {
            replyListeners[postID] = db.collection("posts").document(postID).collection("replies")
                .order(by: "timestamp", descending: false)
                .addSnapshotListener { [weak self] querySnapshot, error in
                    MainActor.assumeIsolated {
                        self?.handleRepliesSnapshot(querySnapshot, error: error, postID: postID)
                    }
                }
        }
    }

    private func handleRepliesSnapshot(_ querySnapshot: QuerySnapshot?, error: Error?, postID: String) {
        if let error {
            report("Failed to fetch replies", error)
            return
        }

        let fetchedReplies: [Reply] = querySnapshot?.documents.compactMap { doc in
            try? doc.data(as: Reply.self)
        } ?? []

        if let index = posts.firstIndex(where: { $0.id == postID }) {
            posts[index].replies = fetchedReplies
        }
    }

    // MARK: - Writing

    /// Adds a new post to Firestore.
    func addPost(title: String, userID: String, displayName: String) {
        let newPost = Post(title: title, userID: userID, displayName: displayName, timestamp: Date())
        do {
            _ = try db.collection("posts").addDocument(from: newPost) { [weak self] error in
                guard let error else { return }
                MainActor.assumeIsolated {
                    self?.report("Failed to add post", error)
                }
            }
        } catch {
            report("Failed to add post", error)
        }
    }

    /// Adds a reply to an existing post.
    func addReply(to post: Post, content: String, userID: String, displayName: String) {
        guard let postID = post.id else { return }
        let newReply = Reply(content: content, userID: userID, displayName: displayName, timestamp: Date())
        do {
            _ = try db.collection("posts").document(postID).collection("replies").addDocument(from: newReply) { [weak self] error in
                guard let error else { return }
                MainActor.assumeIsolated {
                    self?.report("Failed to add reply", error)
                }
            }
        } catch {
            report("Failed to add reply", error)
        }
    }

    private func report(_ context: String, _ error: Error) {
        errorMessage = "\(context): \(error.localizedDescription)"
        Logger.app.error("\(context): \(error.localizedDescription)")
    }
}
