//
//  InlineReplyView.swift
//  CodeBuilder
//
//  Created by aaron perkel on 11/24/24.
//

import SwiftUI

struct InlineReplyView: View {
    var post: Post // the post to which the reply is being added
    var onReplySubmitted: () -> Void // callback to notify parent view after submission

    @Environment(ForumViewModel.self) private var forumViewModel
    @Environment(AuthViewModel.self) private var authViewModel
    @State private var replyContent: String = "" // holds the reply text
    @State private var showingAlert: Bool = false
    @State private var alertMessage: String = ""
    @State private var alertTitle: String = ""

    var body: some View {
        VStack(spacing: 8) {
            // input field for the reply
            TextField("Write a reply...", text: $replyContent)
                .padding(8)
                .background(.quinary)
                .clipShape(.rect(cornerRadius: 8))

            HStack {
                Spacer()
                // submit button
                Button {
                    submitReply()
                } label: {
                    Text("Submit")
                        .font(.subheadline)
                        .padding(8)
                        .background(Color.blue)
                        .foregroundStyle(.white)
                        .clipShape(.rect(cornerRadius: 8))
                }
            }
        }
        .padding(.horizontal)
        .alert(alertTitle, isPresented: $showingAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(alertMessage)
        }
    }

    // validates and submits the reply
    private func submitReply() {
        let trimmedReply = replyContent.trimmingCharacters(in: .whitespacesAndNewlines)

        // check for empty input
        guard !trimmedReply.isEmpty else {
            alertTitle = "Error"
            alertMessage = "Reply content cannot be empty."
            showingAlert = true
            return
        }

        // ensure the user is authenticated
        guard let currentUser = authViewModel.user else {
            alertTitle = "Error"
            alertMessage = "User not authenticated."
            showingAlert = true
            return
        }

        // add the reply via the forum view model
        forumViewModel.addReply(
            to: post,
            content: trimmedReply,
            userID: currentUser.uid,
            displayName: authViewModel.displayName ?? "Anonymous"
        )

        // clear the input and notify parent view
        replyContent = ""
        onReplySubmitted()
    }
}
