//
//  CodeBlock.swift
//  CodeBuilder
//

import Foundation

/// One draggable block of code. Each block has its own identity, so problems
/// with repeated lines (such as several `}`) work correctly.
struct CodeBlock: Identifiable, Hashable {
    let id: UUID
    let text: String

    init(id: UUID = UUID(), text: String) {
        self.id = id
        self.text = text
    }
}

extension Problem {
    /// Fresh blocks for this problem's available lines.
    func makeBlocks() -> [CodeBlock] {
        availableBlocks.map { CodeBlock(text: $0) }
    }

    /// True when the arranged lines match the correct solution exactly.
    func isSolved(by arrangement: [String?]) -> Bool {
        arrangement.map { $0 ?? "" } == correctSolution
    }

    /// For each slot, whether the line placed there is the correct one.
    /// Empty slots count as wrong.
    func lineResults(for arrangement: [String?]) -> [Bool] {
        arrangement.enumerated().map { index, line in
            index < correctSolution.count && line == correctSolution[index]
        }
    }

    /// How far to indent each line when displaying an arrangement, based on its braces.
    /// A line that starts with `}` is outdented; empty slots keep the current level.
    static func indentLevels(for arrangement: [String?]) -> [Int] {
        var depth = 0
        return arrangement.map { line in
            guard let line = line?.trimmingCharacters(in: .whitespaces) else { return depth }
            if line.hasPrefix("}") { depth = max(depth - 1, 0) }
            let level = depth
            let opens = line.filter { $0 == "{" }.count
            let closes = line.filter { $0 == "}" }.count - (line.hasPrefix("}") ? 1 : 0)
            depth = max(depth + opens - closes, 0)
            return level
        }
    }
}

/// Sorts blocks into the categories shown on the problem screen.
enum BlockCategory: String, CaseIterable, Identifiable {
    case initialization = "Initialization"
    case controlFlow = "Control Flow"
    case functions = "Functions"
    case others = "Others"

    var id: String { rawValue }

    private static let initializationKeywords: Set<String> = ["func", "let", "var"]
    private static let controlFlowKeywords: Set<String> = ["if", "for", "while", "return"]

    /// Categorizes by whole words, so `print` or `format` don't count as `in`/`for`.
    static func category(for block: String) -> BlockCategory {
        let words = Set(
            block.split { !($0.isLetter || $0.isNumber || $0 == "_") }.map(String.init)
        )
        if !words.isDisjoint(with: initializationKeywords) {
            return .initialization
        } else if !words.isDisjoint(with: controlFlowKeywords) {
            return .controlFlow
        } else {
            return .functions
        }
    }
}
