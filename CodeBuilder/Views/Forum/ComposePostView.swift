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
    @FocusState private var isFocused: Bool
    @State private var showingAlert: Bool = false // tracks if an alert is shown
    @State private var alertMessage: String = "" // message for the alert

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("What would you like to ask?", text: $newPostTitle, axis: .vertical)
                        .lineLimit(4...10)
                        .focused($isFocused)
                } footer: {
                    Text("Everyone who uses CodeBuilder can see your post and display name.")
                }
            }
            .onAppear { isFocused = true }
            .navigationTitle("New Post")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                // cancel button to dismiss the view
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                // post button to create the new post
                ToolbarItem(placement: .confirmationAction) {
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
