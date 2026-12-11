import SwiftUI

struct HomeView: View {
    /// Switches the app to another tab, such as the daily challenge.
    var selectTab: (AppTab) -> Void = { _ in }

    @Environment(AuthViewModel.self) private var authViewModel
    @Environment(UserStatsViewModel.self) private var userStatsViewModel
    @Environment(ProblemsData.self) private var problemsData

    private var greeting: String {
        if let name = authViewModel.displayName?.split(separator: " ").first, !name.isEmpty {
            "Hi, \(name)"
        } else {
            "Welcome"
        }
    }

    /// The easiest problem the user hasn't solved yet.
    private var nextProblem: Problem? {
        let order: [Difficulty] = [.easy, .medium, .hard]
        return problemsData.problems
            .filter { !userStatsViewModel.isSolved($0) }
            .min { order.firstIndex(of: $0.difficulty)! < order.firstIndex(of: $1.difficulty)! }
    }

    var body: some View {
        NavigationStack {
            List {
                if let daily = problemsData.dailyProblem {
                    Section("Today") {
                        Button {
                            selectTab(.daily)
                        } label: {
                            DailyChallengeCard(problem: daily, isSolved: userStatsViewModel.isSolved(daily))
                        }
                        .buttonStyle(.plain)
                    }
                }

                Section("Your Progress") {
                    StatsRow(
                        solved: problemsData.problems.filter { userStatsViewModel.isSolved($0) }.count,
                        total: problemsData.problems.count,
                        streak: userStatsViewModel.currentStreak
                    )
                    ForEach(Difficulty.allCases) { difficulty in
                        let problems = problemsData.problems.filter { $0.difficulty == difficulty }
                        DifficultyProgressRow(
                            difficulty: difficulty,
                            solved: problems.filter { userStatsViewModel.isSolved($0) }.count,
                            total: problems.count
                        )
                    }
                }

                Section("Up Next") {
                    if let nextProblem {
                        NavigationLink {
                            ProblemDetailView(problem: nextProblem)
                        } label: {
                            ProblemRow(problem: nextProblem, isSolved: false)
                        }
                    } else {
                        Label("You've solved every problem!", systemImage: "trophy.fill")
                            .foregroundStyle(.orange)
                    }
                }

                Section("Learn") {
                    NavigationLink {
                        LearningView()
                    } label: {
                        Label("Coding Articles", systemImage: "book")
                    }
                    NavigationLink {
                        ResumeView()
                    } label: {
                        Label("Resume & Interview Tips", systemImage: "briefcase")
                    }
                }
            }
            .navigationTitle(greeting)
        }
    }
}

/// The daily challenge, tappable to open the Daily tab.
struct DailyChallengeCard: View {
    let problem: Problem
    let isSolved: Bool

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: isSolved ? "checkmark" : "calendar")
                .font(.title2.weight(.semibold))
                .foregroundStyle(.white)
                .frame(width: 52, height: 52)
                .background(isSolved ? AnyShapeStyle(.green) : AnyShapeStyle(.tint), in: .rect(cornerRadius: 14))

            VStack(alignment: .leading, spacing: 4) {
                Text(isSolved ? "Daily Challenge Complete" : "Daily Challenge")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                    .textCase(.uppercase)
                Text(problem.title)
                    .font(.headline)
                DifficultyBadge(difficulty: problem.difficulty)
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.tertiary)
        }
        .padding(.vertical, 6)
        .contentShape(.rect)
    }
}

/// Total solved and current streak, side by side.
struct StatsRow: View {
    let solved: Int
    let total: Int
    let streak: Int

    var body: some View {
        HStack {
            stat(value: "\(solved)/\(total)", label: "Solved", systemImage: "checkmark.seal.fill", color: .green)
            Divider()
            stat(value: "\(streak)", label: "Day Streak", systemImage: "flame.fill", color: .orange)
        }
        .padding(.vertical, 6)
    }

    private func stat(value: String, label: String, systemImage: String, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Label(label, systemImage: systemImage)
                .font(.caption.weight(.semibold))
                .foregroundStyle(color)
            Text(value)
                .font(.title2.bold())
                .monospacedDigit()
                .contentTransition(.numericText())
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}

/// Progress through one difficulty level.
struct DifficultyProgressRow: View {
    let difficulty: Difficulty
    let solved: Int
    let total: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(difficulty.rawValue)
                    .font(.subheadline.weight(.medium))
                Spacer()
                Text("\(solved) of \(total)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .monospacedDigit()
            }
            ProgressView(value: Double(solved), total: Double(max(total, 1)))
                .tint(difficulty.color)
        }
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    HomeView()
        .environment(AuthViewModel())
        .environment(UserStatsViewModel())
        .environment(ProblemsData())
}
