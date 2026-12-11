//
//  Problem.swift
//  CodeBuilder
//
//  Created by Miro Gohacki on 10/17/24.
//

import SwiftUI

enum Difficulty: String, Codable, Hashable {
    case easy = "Easy"
    case medium = "Medium"
    case hard = "Hard"

    /// Color used for the difficulty badge.
    var color: Color {
        switch self {
        case .easy: .green
        case .medium: .orange
        case .hard: .red
        }
    }
}

struct Problem: Identifiable, Codable, Hashable {
    let id: UUID
    let title: String
    let description: String
    let difficulty: Difficulty
    let articleTitle: String
    var availableBlocks: [String]
    let correctSolution: [String]
}
