// ProblemsData.swift

import Foundation
import Observation
import os

@Observable
@MainActor
final class ProblemsData {
    private(set) var problems: [Problem] = [] // all available problems
    private(set) var dailyProblem: Problem? // the daily selected problem

    @ObservationIgnored private let dailyProblemKey = "DailyProblemID" // key for daily problem ID
    @ObservationIgnored private let dailyProblemDateKey = "DailyProblemDate" // key for daily problem date

    init() {
        loadProblems() // load problems from JSON file
        selectDailyProblem() // determine the daily problem
    }

    /// Loads problems from a local JSON file.
    private func loadProblems() {
        guard let url = Bundle.main.url(forResource: "problems", withExtension: "json") else {
            Logger.app.error("Problems file not found.")
            return
        }
        do {
            let data = try Data(contentsOf: url)
            problems = try JSONDecoder().decode([Problem].self, from: data)
        } catch {
            Logger.app.error("Error loading problems: \(error.localizedDescription)")
        }
    }

    /// Selects or retrieves the daily problem.
    private func selectDailyProblem() {
        let today = Calendar.current.startOfDay(for: Date()) // today's date
        let storedDate = UserDefaults.standard.object(forKey: dailyProblemDateKey) as? Date ?? Date(timeIntervalSince1970: 0)

        if Calendar.current.isDate(today, inSameDayAs: storedDate),
           let problemIDString = UserDefaults.standard.string(forKey: dailyProblemKey),
           let problemID = UUID(uuidString: problemIDString),
           let problem = problems.first(where: { $0.id == problemID }) {
            // Use the stored problem if it's for today
            dailyProblem = problem
        } else if let newProblem = problems.randomElement() {
            // Select a new random problem if no valid stored problem exists
            dailyProblem = newProblem
            UserDefaults.standard.set(newProblem.id.uuidString, forKey: dailyProblemKey)
            UserDefaults.standard.set(today, forKey: dailyProblemDateKey)
        }
    }
}
