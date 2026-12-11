//
//  ProblemsView.swift
//  CodeBuilder
//
//  Created by Miro Gohacki on 9/24/24.
//

import SwiftUI

struct ProblemsView: View {
    @Environment(UserStatsViewModel.self) private var userStatsViewModel
    @Environment(ProblemsData.self) private var problemsData
    @State private var searchText = ""
    @State private var difficultyFilter: Difficulty?
    @State private var hideSolved = false

    private var filteredProblems: [Problem] {
        problemsData.problems.filter { problem in
            (difficultyFilter == nil || problem.difficulty == difficultyFilter)
                && (!hideSolved || !userStatsViewModel.isSolved(problem))
                && (searchText.isEmpty || problem.title.localizedStandardContains(searchText))
        }
    }

    private var solvedCount: Int {
        problemsData.problems.filter { userStatsViewModel.isSolved($0) }.count
    }

    var body: some View {
        List {
            if searchText.isEmpty {
                Section {
                    SolvedProgressView(solved: solvedCount, total: problemsData.problems.count)
                }
            }

            Section {
                ForEach(filteredProblems) { problem in
                    NavigationLink {
                        ProblemDetailView(problem: problem)
                    } label: {
                        ProblemRow(problem: problem, isSolved: userStatsViewModel.isSolved(problem))
                    }
                }
            }
        }
        .navigationTitle("Problems")
        .searchable(text: $searchText, prompt: "Search problems")
        .overlay {
            if filteredProblems.isEmpty {
                if searchText.isEmpty {
                    ContentUnavailableView(
                        "No Problems",
                        systemImage: "line.3.horizontal.decrease.circle",
                        description: Text("No problems match these filters.")
                    )
                } else {
                    ContentUnavailableView.search(text: searchText)
                }
            }
        }
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    Picker("Difficulty", selection: $difficultyFilter) {
                        Text("All Difficulties").tag(Difficulty?.none)
                        ForEach(Difficulty.allCases) { difficulty in
                            Text(difficulty.rawValue).tag(Difficulty?.some(difficulty))
                        }
                    }
                    Toggle("Hide Solved", isOn: $hideSolved)
                } label: {
                    Label(
                        "Filter",
                        systemImage: isFiltering
                            ? "line.3.horizontal.decrease.circle.fill"
                            : "line.3.horizontal.decrease.circle"
                    )
                }
            }
        }
    }

    private var isFiltering: Bool {
        difficultyFilter != nil || hideSolved
    }
}

/// One problem in the list.
struct ProblemRow: View {
    let problem: Problem
    let isSolved: Bool

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: isSolved ? "checkmark.circle.fill" : "circle")
                .font(.title3)
                .foregroundStyle(isSolved ? AnyShapeStyle(.green) : AnyShapeStyle(.tertiary))
                .accessibilityLabel(isSolved ? "Solved" : "Not solved")

            VStack(alignment: .leading, spacing: 4) {
                Text(problem.title)
                    .font(.body.weight(.medium))
                Text("\(problem.correctSolution.count) lines")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            DifficultyBadge(difficulty: problem.difficulty)
        }
        .padding(.vertical, 2)
    }
}

/// "7 of 18 solved" with a progress bar.
struct SolvedProgressView: View {
    let solved: Int
    let total: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline) {
                Text("\(solved)")
                    .font(.title.bold())
                    .monospacedDigit()
                    .contentTransition(.numericText())
                Text("of \(total) solved")
                    .foregroundStyle(.secondary)
            }
            ProgressView(value: Double(solved), total: Double(max(total, 1)))
        }
        .padding(.vertical, 4)
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    NavigationStack {
        ProblemsView()
    }
    .environment(UserStatsViewModel())
    .environment(ProblemsData())
}
