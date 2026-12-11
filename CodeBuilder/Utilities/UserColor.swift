//
//  UserColor.swift
//  CodeBuilder
//
//  Created by aaron perkel on 11/27/24.
//

import SwiftUI

enum UserColor {
    // Define a palette of distinct colors
    static let colors: [Color] = [
        .red, .orange, .yellow, .green, .blue,
        .purple, .pink, .teal, .indigo, .cyan
    ]

    /// Index into `colors` for a user. Uses the sum of the ID's UTF-8 bytes, which,
    /// unlike `hashValue`, is the same on every launch and device.
    static func colorIndex(for userID: String) -> Int {
        userID.utf8.reduce(0) { $0 + Int($1) } % colors.count
    }

    /// Returns a stable color for the user's unique identifier.
    static func color(for userID: String) -> Color {
        colors[colorIndex(for: userID)]
    }
}
