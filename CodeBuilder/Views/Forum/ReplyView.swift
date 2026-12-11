//
//  ReplyView.swift
//  CodeBuilder
//
//  Created by aaron perkel on 11/25/24.
//

import SwiftUI

struct ReplyView: View {
    let reply: Reply

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            AvatarView(name: reply.displayName, userID: reply.userID, size: 30)

            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Text(reply.displayName)
                        .font(.subheadline.weight(.semibold))
                    Text(reply.timestamp, format: .relative(presentation: .named))
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                Text(reply.content)
                    .textSelection(.enabled)
            }
        }
        .padding(.vertical, 4)
    }
}
