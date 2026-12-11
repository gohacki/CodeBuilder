//
//  DifficultyBadge.swift
//  CodeBuilder
//

import SwiftUI

/// A small colored capsule naming a problem's difficulty.
struct DifficultyBadge: View {
    let difficulty: Difficulty

    var body: some View {
        Text(difficulty.rawValue)
            .font(.caption.weight(.semibold))
            .foregroundStyle(difficulty.color)
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(difficulty.color.opacity(0.15), in: .capsule)
    }
}

#Preview {
    HStack {
        ForEach(Difficulty.allCases) { DifficultyBadge(difficulty: $0) }
    }
}
