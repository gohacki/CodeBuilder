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
    var errorMessage: String?

    private var db: Firestore { Firestore.firestore() }
    @ObservationIgnored private var postsListener: ListenerRegistration?
    @ObservationIgnored private var replyListeners: [String: ListenerRegistration] = [:]

    /// Starts listening to posts in Firestore. Safe to call more than once.
    func startListening() {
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

    private func handlePostsSnapshot(_ querySnapshot: QuerySnapshot?, error: Error?) {
        if let error {
            errorMessage = "Failed to fetch posts: \(error.localizedDescription)"
            Logger.app.error("Failed to fetch posts: \(error.localizedDescription)")
            return
        }

        let fetchedPosts: [Post] = querySnapshot?.documents.compactMap { doc in
            do {
                var post = try doc.data(as: Post.self)
                post.id = doc.documentID
                return post
            } catch {
                Logger.app.error("Error decoding post: \(error.localizedDescription)")
                return nil
            }
        } ?? []

        posts = fetchedPosts
        setupReplyListeners(for: fetchedPosts)
    }

    private func setupReplyListeners(for posts: [Post]) {
        // Remove existing listeners
        for listener in replyListeners.values {
            listener.remove()
        }
        replyListeners.removeAll()

        // Add listeners for the new posts
        for post in posts {
            guard let postId = post.id else { continue }

            replyListeners[postId] = db.collection("posts").document(postId).collection("replies")
                .order(by: "timestamp", descending: false)
                .addSnapshotListener { [weak self] querySnapshot, error in
                    MainActor.assumeIsolated {
                        self?.handleRepliesSnapshot(querySnapshot, error: error, postId: postId)
                    }
                }
        }
    }

    private func handleRepliesSnapshot(_ querySnapshot: QuerySnapshot?, error: Error?, postId: String) {
        if let error {
            errorMessage = "Failed to fetch replies: \(error.localizedDescription)"
            Logger.app.error("Failed to fetch replies: \(error.localizedDescription)")
            return
        }

        let fetchedReplies: [Reply] = querySnapshot?.documents.compactMap { doc in
            try? doc.data(as: Reply.self)
        } ?? []

        if let index = posts.firstIndex(where: { $0.id == postId }) {
            posts[index].replies = fetchedReplies
        }
    }

    /// Adds a new post to Firestore.
    func addPost(title: String, userID: String, displayName: String) {
        let newPost = Post(title: title, userID: userID, displayName: displayName, timestamp: Date())
        do {
            _ = try db.collection("posts").addDocument(from: newPost)
        } catch {
            errorMessage = "Failed to add post: \(error.localizedDescription)"
            Logger.app.error("Error adding post: \(error.localizedDescription)")
        }
    }

    /// Adds a reply to an existing post.
    func addReply(to post: Post, content: String, userID: String, displayName: String) {
        guard let postId = post.id else { return }
        let newReply = Reply(content: content, userID: userID, displayName: displayName, timestamp: Date())
        do {
            _ = try db.collection("posts").document(postId).collection("replies").addDocument(from: newReply)
        } catch {
            errorMessage = "Failed to add reply: \(error.localizedDescription)"
            Logger.app.error("Error adding reply: \(error.localizedDescription)")
        }
    }
}
