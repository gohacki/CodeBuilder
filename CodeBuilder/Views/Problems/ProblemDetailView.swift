import SwiftUI

/// Solve a problem by putting its shuffled lines of code in the right order.
/// Tap a block to place it in the next empty line, tap a placed block to take it back,
/// or drag blocks between lines.
struct ProblemDetailView: View {
    let problem: Problem
    var isDailyChallenge = false

    @Environment(UserStatsViewModel.self) private var userStatsViewModel
    @State private var availableBlocks: [CodeBlock]
    @State private var slots: [CodeBlock?] // the user's arrangement, one slot per solution line
    @State private var lineResults: [Bool]? // set by Check, cleared when the arrangement changes
    @State private var solvedThisSession = false
    @State private var failedAttempts = 0
    @State private var showArticle = false

    init(problem: Problem, isDailyChallenge: Bool = false) {
        self.problem = problem
        self.isDailyChallenge = isDailyChallenge
        _availableBlocks = State(initialValue: problem.makeBlocks().shuffled())
        _slots = State(initialValue: Array(repeating: nil, count: problem.correctSolution.count))
    }

    /// Solved now, or in an earlier session according to the user's stats.
    private var isProblemSolved: Bool {
        solvedThisSession || userStatsViewModel.isSolved(problem)
    }

    private var firstEmptySlot: Int? {
        slots.firstIndex { $0 == nil }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                header

                if let lineResults {
                    ResultBanner(
                        correctLines: lineResults.filter { $0 }.count,
                        totalLines: lineResults.count,
                        articleTitle: problem.articleTitle,
                        openArticle: { showArticle = true }
                    )
                    .transition(.move(edge: .top).combined(with: .opacity))
                }

                solutionSection
                blocksSection
            }
            .padding()
            .frame(maxWidth: 720)
            .frame(maxWidth: .infinity)
            .animation(.snappy, value: slots)
            .animation(.snappy, value: availableBlocks)
            .animation(.snappy, value: lineResults)
        }
        .background(Color(.systemGroupedBackground))
        .safeAreaInset(edge: .bottom) {
            checkButton
        }
        .navigationTitle(isDailyChallenge ? "Daily Challenge" : problem.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItemGroup(placement: .topBarTrailing) {
                Button("Read Article", systemImage: "book") {
                    showArticle = true
                }
                Button("Start Over", systemImage: "arrow.counterclockwise") {
                    resetSolution()
                }
                .disabled(slots.allSatisfy { $0 == nil })
            }
        }
        .sheet(isPresented: $showArticle) {
            NavigationStack {
                MarkdownArticleView(articleTitle: problem.articleTitle)
                    .toolbar {
                        ToolbarItem(placement: .confirmationAction) {
                            Button("Done") { showArticle = false }
                        }
                    }
            }
        }
        .onChange(of: slots) {
            lineResults = nil
        }
        .sensoryFeedback(.selection, trigger: slots)
        .sensoryFeedback(.success, trigger: solvedThisSession) { _, solved in solved }
        .sensoryFeedback(.error, trigger: failedAttempts)
    }

    // MARK: - Sections

    private var header: some View {
        VStack(alignment: .leading, spacing: 10) {
            if isDailyChallenge {
                Text(Date.now, format: .dateTime.weekday(.wide).month(.wide).day())
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.tint)
                    .textCase(.uppercase)
            }

            Text(problem.title)
                .font(.title2.bold())

            HStack(spacing: 8) {
                DifficultyBadge(difficulty: problem.difficulty)
                if isProblemSolved {
                    Label("Solved", systemImage: "checkmark.circle.fill")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.green)
                }
            }

            Text(problem.description)
                .font(.body)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var solutionSection: some View {
        let indents = Problem.indentLevels(for: slots.map { $0?.text })
        let filled = slots.compactMap { $0 }.count

        return VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Your Solution")
                    .font(.headline)
                Spacer()
                Text("\(filled) of \(slots.count) lines")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .monospacedDigit()
            }

            VStack(alignment: .leading, spacing: 6) {
                ForEach(slots.indices, id: \.self) { index in
                    HStack(spacing: 10) {
                        Text("\(index + 1)")
                            .font(.caption.monospacedDigit())
                            .foregroundStyle(.tertiary)
                            .frame(minWidth: 20, alignment: .trailing)
                            .accessibilityHidden(true)

                        slot(at: index)
                            .padding(.leading, CGFloat(indents[index]) * 18)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
            }
            .padding(12)
            .background(Color(.secondarySystemGroupedBackground), in: .rect(cornerRadius: 16))
        }
    }

    @ViewBuilder
    private func slot(at index: Int) -> some View {
        Group {
            if let block = slots[index] {
                CodeBlockView(code: block.text, status: status(at: index))
                    .draggable(block.id.uuidString)
                    .onTapGesture {
                        returnToAvailable(at: index)
                    }
                    .accessibilityLabel("Line \(index + 1): \(block.text)")
                    .accessibilityHint("Double-tap to remove this line")
                    .accessibilityAddTraits(.isButton)
            } else {
                EmptySlotView(isNext: index == firstEmptySlot)
                    .accessibilityLabel("Line \(index + 1), empty")
            }
        }
        .dropDestination(for: String.self) { items, _ in
            guard let idString = items.first, let id = UUID(uuidString: idString) else { return false }
            return place(blockID: id, at: index)
        }
    }

    private var blocksSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Blocks")
                .font(.headline)

            if availableBlocks.isEmpty {
                Text(lineResults == nil ? "All blocks are placed. Tap Check when you're ready." : "Tap a line to take it back out.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, minHeight: 60)
            } else {
                ForEach(BlockCategory.allCases) { category in
                    let blocks = availableBlocks.filter { BlockCategory.category(for: $0.text) == category }
                    if !blocks.isEmpty {
                        VStack(alignment: .leading, spacing: 6) {
                            Text(category.rawValue)
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(.secondary)
                                .textCase(.uppercase)

                            FlowLayout(spacing: 8) {
                                ForEach(blocks) { block in
                                    CodeBlockView(code: block.text)
                                        .draggable(block.id.uuidString)
                                        .onTapGesture {
                                            placeInNextSlot(block)
                                        }
                                        .accessibilityLabel(block.text)
                                        .accessibilityHint("Double-tap to add as the next line")
                                        .accessibilityAddTraits(.isButton)
                                }
                            }
                        }
                    }
                }
            }
        }
        // Dropping a placed block back here takes it out of the solution.
        .dropDestination(for: String.self) { items, _ in
            guard let idString = items.first, let id = UUID(uuidString: idString),
                  let index = slots.firstIndex(where: { $0?.id == id }) else { return false }
            returnToAvailable(at: index)
            return true
        }
    }

    private var checkButton: some View {
        Button(action: checkSolution) {
            Text(firstEmptySlot == nil ? "Check Solution" : "Fill Every Line to Check")
                .font(.headline)
                .frame(maxWidth: .infinity)
        }
        .buttonStyle(.borderedProminent)
        .buttonBorderShape(.capsule)
        .controlSize(.large)
        .disabled(firstEmptySlot != nil)
        .padding(.horizontal)
        .padding(.vertical, 8)
        .frame(maxWidth: 720)
        .frame(maxWidth: .infinity)
        .background(.bar)
    }

    private func status(at index: Int) -> CodeBlockView.Status {
        guard let lineResults, index < lineResults.count else { return .placed }
        return lineResults[index] ? .correct : .incorrect
    }

    // MARK: - Actions

    private func checkSolution() {
        let results = problem.lineResults(for: slots.map { $0?.text })
        lineResults = results
        if results.allSatisfy({ $0 }) {
            solvedThisSession = true
            Task { await userStatsViewModel.problemSolved(problemID: problem.id) }
        } else {
            failedAttempts += 1
        }
    }

    /// Clears the arrangement and reshuffles. A problem that was already solved stays solved.
    private func resetSolution() {
        slots = Array(repeating: nil, count: problem.correctSolution.count)
        availableBlocks = problem.makeBlocks().shuffled()
    }

    private func placeInNextSlot(_ block: CodeBlock) {
        guard let index = firstEmptySlot else { return }
        _ = place(blockID: block.id, at: index)
    }

    /// Puts a block into a slot. Blocks dragged from another slot move rather than copy;
    /// a block already in the target slot goes back to the available blocks.
    private func place(blockID: UUID, at index: Int) -> Bool {
        let block: CodeBlock
        if let availableIndex = availableBlocks.firstIndex(where: { $0.id == blockID }) {
            block = availableBlocks.remove(at: availableIndex)
        } else if let sourceIndex = slots.firstIndex(where: { $0?.id == blockID }), let moved = slots[sourceIndex] {
            guard sourceIndex != index else { return true }
            slots[sourceIndex] = nil
            block = moved
        } else {
            return false
        }

        if let replaced = slots[index] {
            availableBlocks.append(replaced)
        }
        slots[index] = block
        return true
    }

    private func returnToAvailable(at index: Int) {
        guard let block = slots[index] else { return }
        slots[index] = nil
        availableBlocks.append(block)
    }
}

// MARK: - Supporting Views

/// An empty line in the solution. The next line to fill is highlighted.
struct EmptySlotView: View {
    var isNext = false

    var body: some View {
        RoundedRectangle(cornerRadius: 10)
            .strokeBorder(
                isNext ? Color.accentColor : Color(.separator),
                style: StrokeStyle(lineWidth: 1.5, dash: [5, 4])
            )
            .background(
                (isNext ? Color.accentColor.opacity(0.06) : Color.clear),
                in: .rect(cornerRadius: 10)
            )
            .frame(height: 44)
            .overlay(alignment: .leading) {
                if isNext {
                    Text("Tap a block below")
                        .font(.footnote)
                        .foregroundStyle(.tint)
                        .padding(.leading, 12)
                }
            }
    }
}

/// Feedback shown after checking a solution.
struct ResultBanner: View {
    let correctLines: Int
    let totalLines: Int
    let articleTitle: String
    let openArticle: () -> Void

    private var isSolved: Bool { correctLines == totalLines }

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: isSolved ? "checkmark.seal.fill" : "exclamationmark.triangle.fill")
                .font(.title2)
                .foregroundStyle(isSolved ? .green : .orange)

            VStack(alignment: .leading, spacing: 4) {
                Text(isSolved ? "Solved! Nice work." : "Not quite yet")
                    .font(.headline)
                if isSolved {
                    Button("Read more about \(articleTitle)", action: openArticle)
                        .font(.subheadline)
                } else {
                    Text("\(correctLines) of \(totalLines) lines are in the right place. Lines marked in red need to move.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }
            Spacer(minLength: 0)
        }
        .padding()
        .background((isSolved ? Color.green : Color.orange).opacity(0.12), in: .rect(cornerRadius: 16))
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    NavigationStack {
        ProblemDetailView(problem: Problem(
            id: UUID(),
            title: "Print Hello World",
            description: "Arrange the code blocks to print 'Hello World' in the console.",
            difficulty: .easy,
            articleTitle: "Hello World",
            availableBlocks: ["func greet() {", "print(\"Hello World\")", "}"],
            correctSolution: ["func greet() {", "print(\"Hello World\")", "}"]
        ))
    }
    .environment(UserStatsViewModel())
}
