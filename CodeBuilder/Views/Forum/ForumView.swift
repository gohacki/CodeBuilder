// Views/Forum/ForumView.swift

import SwiftUI

struct ForumView: View {
    @Environment(ForumViewModel.self) private var forumViewModel // manages forum data

    @State private var showingComposePost = false // tracks if the compose post view is open

    var body: some View {
        NavigationStack {
            VStack {
                Divider()
                    .padding(.vertical, 5)

                // list of posts
                List {
                    ForEach(forumViewModel.posts) { post in
                        PostView(post: post) // renders each post
                            .listRowInsets(EdgeInsets()) // removes extra padding around rows
                    }
                }
                .listStyle(.plain)
            }
            .navigationTitle("Forum")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    // button to create a new post
                    Button {
                        showingComposePost = true
                    } label: {
                        Image(systemName: "square.and.pencil")
                    }
                }
            }
            .sheet(isPresented: $showingComposePost) {
                ComposePostView() // view for composing a new post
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
        .applyBackgroundGradient()
    }
}

#Preview {
    ForumView()
        .environment(AuthViewModel())
        .environment(ForumViewModel())
}
