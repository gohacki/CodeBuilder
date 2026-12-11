//
//  PostDetailView.swift
//  CodeBuilder
//
//  Created by aaron perkel on 11/25/24.
//

import SwiftUI

/// A post with its replies and a field for writing a new reply.
struct PostDetailView: View {
    let postID: String?

    @Environment(ForumViewModel.self) private var forumViewModel
    @Environment(AuthViewModel.self) private var authViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var replyText = ""
    @FocusState private var isReplyFieldFocused: Bool

    /// Read from the view model so replies update live.
    private var post: Post? {
        forumViewModel.posts.first { $0.id == postID }
    }

    var body: some View {
        Group {
            if let post {
                List {
                    Section {
                        VStack(alignment: .leading, spacing: 12) {
                            HStack(spacing: 12) {
                                AvatarView(name: post.displayName, userID: post.userID)
                                VStack(alignment: .leading) {
                                    Text(post.displayName)
                                        .font(.headline)
                                    Text(post.timestamp, format: .dateTime.month(.abbreviated).day().year().hour().minute())
                                        .font(.subheadline)
                                        .foregroundStyle(.secondary)
                                }
                            }
                            Text(post.title)
                                .font(.title3)
                                .textSelection(.enabled)
                        }
                        .padding(.vertical, 4)
                    }

                    Section(post.replies.isEmpty ? "No Replies Yet" : "Replies") {
                        ForEach(post.replies) { reply in
                            ReplyView(reply: reply)
                                .swipeActions {
                                    if canDelete(reply, in: post) {
                                        Button("Delete", systemImage: "trash", role: .destructive) {
                                            Task { await forumViewModel.deleteReply(reply, from: post) }
                                        }
                                    }
                                }
                        }
                    }
                }
                .safeAreaInset(edge: .bottom) {
                    replyBar(for: post)
                }
            } else {
                // The post was deleted while open.
                ContentUnavailableView("Post Deleted", systemImage: "trash")
            }
        }
        .navigationTitle("Post")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func replyBar(for post: Post) -> some View {
        HStack(alignment: .bottom, spacing: 8) {
            TextField("Write a reply", text: $replyText, axis: .vertical)
                .lineLimit(1...5)
                .focused($isReplyFieldFocused)
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(Color(.secondarySystemGroupedBackground), in: .rect(cornerRadius: 20))

            Button {
                submitReply(to: post)
            } label: {
                Image(systemName: "arrow.up.circle.fill")
                    .font(.system(size: 34))
            }
            .disabled(trimmedReply.isEmpty)
            .accessibilityLabel("Send Reply")
        }
        .padding(.horizontal)
        .padding(.vertical, 8)
        .background(.bar)
    }

    private var trimmedReply: String {
        replyText.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private func canDelete(_ reply: Reply, in post: Post) -> Bool {
        guard let uid = authViewModel.user?.uid else { return false }
        return reply.userID == uid || post.userID == uid
    }

    private func submitReply(to post: Post) {
        guard !trimmedReply.isEmpty, let user = authViewModel.user else { return }
        forumViewModel.addReply(
            to: post,
            content: trimmedReply,
            userID: user.uid,
            displayName: authViewModel.displayName ?? "Anonymous"
        )
        replyText = ""
        isReplyFieldFocused = false
    }
}
