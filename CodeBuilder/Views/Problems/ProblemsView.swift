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

    var body: some View {
        NavigationView {
                List(problemsData.problems) { problem in
                    NavigationLink(destination: ProblemDetailView(problem: problem)) {
                        VStack(alignment: .leading) {
                            HStack {
                                Text(problem.title)
                                    .font(.headline)
                                if userStatsViewModel.solvedProblemIDs.contains(problem.id.uuidString) {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundStyle(.green) // checkmark for solved problems
                                }
                            }
                            HStack {
                                Text("Difficulty:")
                                    .font(.caption)
                                
                                Text(problem.difficulty.rawValue)
                                    .font(.caption)
                                    .padding(4)
                                    .background(problem.difficulty.color) // color shows difficulty
                                    .foregroundStyle(.white)
                                    .clipShape(.rect(cornerRadius: 5))
                            }
                        }
                    }
                }
                .navigationTitle("Problems") // title for the screen
        }
        .applyBackgroundGradient()
    }
}

#Preview {
    ProblemsView()
        .environment(UserStatsViewModel())
        .environment(ProblemsData())
}
