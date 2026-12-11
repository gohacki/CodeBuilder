//
//  DailyChallengeView.swift
//  CodeBuilder
//
//  Created by aaron perkel on 9/25/24.
//

import SwiftUI

struct DailyChallengeView: View {
    @Environment(ProblemsData.self) private var problemsData

    var body: some View {
        NavigationStack {
            if let dailyProblem = problemsData.dailyProblem {
                ProblemDetailView(problem: dailyProblem, isDailyChallenge: true)
                    .id(dailyProblem.id) // start fresh when the daily problem changes
            } else {
                ContentUnavailableView(
                    "No Daily Challenge",
                    systemImage: "calendar.badge.exclamationmark",
                    description: Text("Check back tomorrow for a new problem.")
                )
                .navigationTitle("Daily Challenge")
            }
        }
    }
}

#Preview {
    DailyChallengeView()
        .environment(ProblemsData())
        .environment(UserStatsViewModel())
}
