//
//  CodeBlockView.swift
//  CodeBuilder
//
//  Created by aaron perkel on 10/28/24.
//

import SwiftUI

/// One line of code shown as a block.
struct CodeBlockView: View {
    enum Status {
        case available, placed, correct, incorrect
    }

    let code: String
    var status: Status = .available

    var body: some View {
        Text(code)
            .font(.system(.callout, design: .monospaced))
            .foregroundStyle(.primary)
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .frame(minHeight: 44)
            .background(fill, in: .rect(cornerRadius: 10))
            .overlay {
                RoundedRectangle(cornerRadius: 10)
                    .strokeBorder(stroke, lineWidth: status == .available ? 1 : 1.5)
            }
            .contentShape(.rect(cornerRadius: 10))
    }

    private var fill: Color {
        switch status {
        case .available: Color(.secondarySystemGroupedBackground)
        case .placed: Color.accentColor.opacity(0.12)
        case .correct: Color.green.opacity(0.15)
        case .incorrect: Color.red.opacity(0.15)
        }
    }

    private var stroke: Color {
        switch status {
        case .available: Color(.separator)
        case .placed: Color.accentColor.opacity(0.5)
        case .correct: .green
        case .incorrect: .red
        }
    }
}

#Preview(traits: .sizeThatFitsLayout) {
    VStack(alignment: .leading) {
        CodeBlockView(code: "print(\"Hello World\")")
        CodeBlockView(code: "func greet() {", status: .placed)
        CodeBlockView(code: "}", status: .correct)
        CodeBlockView(code: "return x", status: .incorrect)
    }
    .padding()
}
