//
//  AvatarView.swift
//  CodeBuilder
//

import SwiftUI

/// A circle with the user's initials, in a color that stays the same for each user.
struct AvatarView: View {
    let name: String
    let userID: String
    var size: CGFloat = 40

    private var initials: String {
        let letters = name.split(separator: " ").prefix(2).compactMap(\.first)
        return letters.isEmpty ? "?" : String(letters).uppercased()
    }

    var body: some View {
        Text(initials)
            .font(.system(size: size * 0.4, weight: .semibold, design: .rounded))
            .foregroundStyle(.white)
            .frame(width: size, height: size)
            .background(UserColor.color(for: userID).gradient, in: .circle)
            .accessibilityHidden(true)
    }
}

#Preview {
    HStack {
        AvatarView(name: "Aaron Perkel", userID: "abc")
        AvatarView(name: "miro", userID: "user-123", size: 64)
    }
}
