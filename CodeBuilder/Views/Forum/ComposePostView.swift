//
//  ComposePostView.swift
//  CodeBuilder
//
//  Created by aaron perkel on 11/25/24.
//

import SwiftUI

struct ComposePostView: View {
    @Environment(ForumViewModel.self) private var forumViewModel // forum data management
    @Environment(AuthViewModel.self) private var authViewModel // user authentication
    @Environment(\.dismiss) var dismiss // dismisses the view

    @State private var newPostTitle: String = "" // holds the new post's title
    @State private var showingAlert: Bool = false // tracks if an alert is shown
    @State private var alertMessage: String = "" // message for the alert

    var body: some View {
        NavigationStack {
            VStack {
                // input field for the post title
                TextField("Enter your question", text: $newPostTitle)
                    .padding()
                    .background(.quinary)
                    .clipShape(.rect(cornerRadius: 10))
                    .padding()

                Spacer()
            }
            .navigationTitle("New Post")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                // cancel button to dismiss the view
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                // post button to create the new post
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Post") {
                        createNewPost()
                    }
                    .disabled(newPostTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
            .alert("Error", isPresented: $showingAlert) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(alertMessage)
            }
        }
    }

    // validates and creates the new post
    private func createNewPost() {
        let trimmedTitle = newPostTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedTitle.isEmpty else {
            alertMessage = "Post title cannot be empty."
            showingAlert = true
            return
        }

        guard let currentUser = authViewModel.user else {
            alertMessage = "User not authenticated."
            showingAlert = true
            return
        }

        // add the post to the forum
        forumViewModel.addPost(
            title: trimmedTitle,
            userID: currentUser.uid,
            displayName: authViewModel.displayName ?? "Anonymous"
        )

        dismiss() // close the compose view after posting
    }
}
