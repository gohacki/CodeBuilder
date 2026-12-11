// Views/Forum/ForumView.swift

import SwiftUI

struct ForumView: View {
    @Environment(ForumViewModel.self) private var forumViewModel
    @Environment(AuthViewModel.self) private var authViewModel

    @State private var showingComposePost = false
    @State private var postToDelete: Post?

    var body: some View {
        NavigationStack {
            List {
                ForEach(forumViewModel.posts) { post in
                    NavigationLink {
                        PostDetailView(postID: post.id)
                    } label: {
                        PostRow(post: post)
                    }
                    .swipeActions {
                        if post.userID == authViewModel.user?.uid {
                            Button("Delete", systemImage: "trash", role: .destructive) {
                                postToDelete = post
                            }
                        }
                    }
                }
            }
            .overlay {
                if !forumViewModel.hasLoadedPosts {
                    ProgressView()
                } else if forumViewModel.posts.isEmpty {
                    ContentUnavailableView {
                        Label("No Posts Yet", systemImage: "bubble.left.and.bubble.right")
                    } description: {
                        Text("Ask a question or share a tip with other learners.")
                    } actions: {
                        Button("New Post") { showingComposePost = true }
                            .buttonStyle(.borderedProminent)
                    }
                }
            }
            .navigationTitle("Forum")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("New Post", systemImage: "square.and.pencil") {
                        showingComposePost = true
                    }
                }
            }
            .sheet(isPresented: $showingComposePost) {
                ComposePostView()
            }
            .confirmationDialog(
                "Delete this post and its replies?",
                isPresented: Binding(
                    get: { postToDelete != nil },
                    set: { if !$0 { postToDelete = nil } }
                ),
                titleVisibility: .visible,
                presenting: postToDelete
            ) { post in
                Button("Delete Post", role: .destructive) {
                    Task { await forumViewModel.deletePost(post) }
                }
            }
            .alert("Error", isPresented: Binding(
                get: { forumViewModel.errorMessage != nil },
                set: { if !$0 { forumViewModel.errorMessage = nil } }
            )) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(forumViewModel.errorMessage ?? "")
            }
        }
    }
}

/// A post in the forum list.
struct PostRow: View {
    let post: Post

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            AvatarView(name: post.displayName, userID: post.userID, size: 36)

            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Text(post.displayName)
                        .font(.subheadline.weight(.semibold))
                    Text(post.timestamp, format: .relative(presentation: .named))
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                Text(post.title)
                    .font(.body)
                    .lineLimit(3)
                Label(
                    post.replies.count == 1 ? "1 reply" : "\(post.replies.count) replies",
                    systemImage: "bubble.left"
                )
                .font(.caption)
                .foregroundStyle(.secondary)
                .padding(.top, 2)
            }
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    ForumView()
        .environment(AuthViewModel())
        .environment(ForumViewModel())
}
