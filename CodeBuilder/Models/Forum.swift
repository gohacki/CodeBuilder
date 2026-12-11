//
//  Forum.swift
//  CodeBuilder
//
//  Created by Miro Gohacki on 11/17/24.
//

import Foundation
import FirebaseFirestore

// MARK: - Reply Model

struct Reply: Identifiable, Codable {
    @DocumentID var id: String?
    var content: String
    var userID: String
    var displayName: String
    var timestamp: Date
}

// MARK: - Post Model

struct Post: Identifiable, Codable {
    @DocumentID var id: String?
    var title: String
    var userID: String
    var displayName: String
    var timestamp: Date

    /// Replies are loaded from the post's `replies` subcollection, not decoded from the post document.
    var replies: [Reply] = []

    // `id` is set from the document ID after decoding; `replies` is never stored on the post.
    enum CodingKeys: String, CodingKey {
        case title
        case userID
        case displayName
        case timestamp
    }

    init(title: String, userID: String, displayName: String, timestamp: Date, replies: [Reply] = []) {
        self.title = title
        self.userID = userID
        self.displayName = displayName
        self.timestamp = timestamp
        self.replies = replies
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        title = try container.decode(String.self, forKey: .title)
        userID = try container.decode(String.self, forKey: .userID)
        displayName = try container.decode(String.self, forKey: .displayName)
        timestamp = try container.decode(Date.self, forKey: .timestamp)
        replies = []
    }
}
