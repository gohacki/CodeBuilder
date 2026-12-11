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
        refreshDailyProblem() // determine the daily problem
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

    /// Picks today's problem, keeping the stored one if it was chosen today.
    /// Called at launch and whenever the app returns to the foreground.
    func refreshDailyProblem(now: Date = Date()) {
        let defaults = UserDefaults.standard
        let storedID = defaults.string(forKey: dailyProblemKey).flatMap(UUID.init(uuidString:))
        let storedDate = defaults.object(forKey: dailyProblemDateKey) as? Date

        if let stored = Self.storedDailyProblem(in: problems, storedID: storedID, storedDate: storedDate, now: now) {
            if dailyProblem?.id != stored.id {
                dailyProblem = stored
            }
        } else if let newProblem = problems.randomElement() {
            // Select a new random problem if no valid stored problem exists for today
            dailyProblem = newProblem
            defaults.set(newProblem.id.uuidString, forKey: dailyProblemKey)
            defaults.set(Calendar.current.startOfDay(for: now), forKey: dailyProblemDateKey)
        }
    }

    /// The stored daily problem if it was chosen on the same calendar day as `now` and still exists.
    nonisolated static func storedDailyProblem(
        in problems: [Problem],
        storedID: UUID?,
        storedDate: Date?,
        now: Date,
        calendar: Calendar = .current
    ) -> Problem? {
        guard let storedID, let storedDate, calendar.isDate(storedDate, inSameDayAs: now) else { return nil }
        return problems.first { $0.id == storedID }
    }
}
