import SwiftUI

struct ProblemDetailView: View {
    let problem: Problem
    @Environment(UserStatsViewModel.self) private var userStatsViewModel
    @State private var availableBlocks: [CodeBlock]
    @State private var slots: [CodeBlock?] // the user's arrangement, one slot per solution line
    @State private var solvedThisSession = false
    @State private var showArticle = false
    @State private var showingAlert = false
    @State private var alertMessage = ""

    // initializer to set up the available blocks and empty solution slots
    init(problem: Problem) {
        self.problem = problem
        _availableBlocks = State(initialValue: problem.makeBlocks())
        _slots = State(initialValue: Array(repeating: nil, count: problem.correctSolution.count))
    }

    /// Solved now, or in an earlier session according to the user's stats.
    private var isProblemSolved: Bool {
        solvedThisSession || userStatsViewModel.solvedProblemIDs.contains(problem.id.uuidString)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                if isProblemSolved {
                    Text("🎉 Congratulations! You've solved this problem.")
                        .font(.headline)
                        .foregroundStyle(.green)
                        .padding() // success message
                }

                ProblemHeaderView(problem: problem) // shows title, description, and difficulty

                AvailableBlocksSection(availableBlocks: availableBlocks) // shows the available blocks to drag

                VStack(alignment: .leading, spacing: 10) {
                    Text("Your Solution")
                        .font(.headline)

                    DragGestureList(slots: $slots, availableBlocks: $availableBlocks) // area for arranging blocks
                }
                .padding()

                SolutionButtonsSection(
                    checkSolution: checkSolution, // check if the solution is correct
                    resetSolution: resetSolution, // reset the current solution
                    openArticle: {
                        showArticle = true // open the article view
                    }
                )
            }
            .padding()
        }
        .sheet(isPresented: $showArticle) {
            MarkdownArticleView(articleTitle: problem.articleTitle) // show the article
        }
        .alert("Result", isPresented: $showingAlert) { // alert for correct/incorrect feedback
            Button("OK", role: .cancel) {}
        } message: {
            Text(alertMessage)
        }
    }

    private func checkSolution() {
        if problem.isSolved(by: slots.map { $0?.text }) {
            solvedThisSession = true
            Task { await userStatsViewModel.problemSolved(problemID: problem.id) }
            alertMessage = "🎉 Well done! You've solved the problem."
        } else {
            alertMessage = "❌ Some blocks are incorrect. Please try again."
        }
        showingAlert = true
    }

    /// Clears the arrangement. A problem that was already solved stays solved.
    private func resetSolution() {
        slots = Array(repeating: nil, count: problem.correctSolution.count)
        availableBlocks = problem.makeBlocks()
    }
}

// section for displaying available blocks in categories
struct AvailableBlocksSection: View {
    let availableBlocks: [CodeBlock]
    @State private var expandedCategories: Set<BlockCategory> = Set(BlockCategory.allCases)

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Available Blocks")
                .font(.headline)

            ForEach(BlockCategory.allCases) { category in
                let blocks = availableBlocks.filter { BlockCategory.category(for: $0.text) == category }
                if !blocks.isEmpty {
                    VStack(alignment: .leading) {
                        CategoryHeader(category: category.rawValue, isExpanded: expandedCategories.contains(category)) {
                            toggleCategory(category) // collapse/expand logic
                        }

                        if expandedCategories.contains(category) {
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 10) {
                                    ForEach(blocks) { block in
                                        CodeBlockView(code: block.text, backgroundColor: Color.blue.opacity(0.1))
                                            .draggable(block.id.uuidString) // enable dragging blocks
                                    }
                                }
                            }
                            .padding(.bottom, 10)
                        }
                    }
                    .padding(.horizontal)
                }
            }
        }
        .padding()
    }

    private func toggleCategory(_ category: BlockCategory) {
        if expandedCategories.contains(category) {
            expandedCategories.remove(category)
        } else {
            expandedCategories.insert(category)
        }
    }
}

// header for each block category
struct CategoryHeader: View {
    let category: String
    let isExpanded: Bool
    let toggle: () -> Void

    var body: some View {
        HStack {
            Text(category)
                .font(.subheadline)
                .bold()
            Spacer()
            Button(action: toggle) {
                Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                    .foregroundStyle(.blue)
            }
        }
        .padding(.vertical, 5)
    }
}

// list for arranging the blocks
struct DragGestureList: View {
    @Binding var slots: [CodeBlock?]
    @Binding var availableBlocks: [CodeBlock]

    var body: some View {
        VStack {
            ForEach(slots.indices, id: \.self) { index in
                Group {
                    if let block = slots[index] {
                        CodeBlockView(code: block.text, backgroundColor: Color.blue.opacity(0.2))
                            .draggable(block.id.uuidString)
                            .onTapGesture {
                                returnToAvailable(at: index) // tap a placed block to take it back out
                            }
                    } else {
                        DropZoneView() // empty slot for a block
                    }
                }
                .dropDestination(for: String.self) { items, _ in
                    guard let idString = items.first, let id = UUID(uuidString: idString) else { return false }
                    return place(blockID: id, at: index)
                }
                .padding(.vertical, 4)
            }
        }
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

// empty space for dropped blocks
struct DropZoneView: View {
    var body: some View {
        RoundedRectangle(cornerRadius: 10)
            .stroke(Color.gray.opacity(0.5), lineWidth: 2)
            .frame(height: 50)
            .overlay(
                Text("Drop Here")
                    .foregroundStyle(.gray)
            )
            .background(Color.gray.opacity(0.1))
            .clipShape(.rect(cornerRadius: 10))
    }
}

struct SolutionButtonsSection: View {
    let checkSolution: () -> Void
    let resetSolution: () -> Void
    let openArticle: () -> Void

    var body: some View {
        HStack(spacing: 20) {
            Button(action: checkSolution) {
                Text("Check Solution")
                    .font(.headline)
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Color.accentColor)
                    .foregroundStyle(.white)
                    .clipShape(.rect(cornerRadius: 10))
            }

            Button(action: resetSolution) {
                Text("Reset")
                    .font(.headline)
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Color.red)
                    .foregroundStyle(.white)
                    .clipShape(.rect(cornerRadius: 10))
            }
        }
        .padding(.horizontal)

        Button(action: openArticle) {
            Text("Read Article 📖")
                .font(.headline)
                .padding()
                .frame(maxWidth: .infinity)
                .background(Color.green)
                .foregroundStyle(.white)
                .clipShape(.rect(cornerRadius: 10))
        }
        .padding(.horizontal)
    }
}

#Preview(traits: .sizeThatFitsLayout) {
    DragGestureList(
        slots: .constant([CodeBlock(text: "func example() {"), nil]),
        availableBlocks: .constant([CodeBlock(text: "print(\"Sample\")"), CodeBlock(text: "}")])
    )
}

#Preview(traits: .sizeThatFitsLayout) {
    DropZoneView()
}
