//
//  StreakCalculator.swift
//  CodeBuilder
//

import Foundation

/// Daily-streak math, kept free of Firebase so it can be unit tested.
enum StreakCalculator {
    /// Returns the streak after solving a problem at `now`.
    /// - Same calendar day as the last solve: unchanged, but at least 1.
    /// - Next calendar day: +1.
    /// - Any longer gap, or no previous solve: 1.
    static func nextStreak(current: Int, lastSolved: Date?, now: Date, calendar: Calendar = .current) -> Int {
        guard let lastSolved else { return 1 }
        let lastDay = calendar.startOfDay(for: lastSolved)
        let today = calendar.startOfDay(for: now)
        let days = calendar.dateComponents([.day], from: lastDay, to: today).day ?? 0
        switch days {
        case ...0: return max(current, 1)
        case 1: return current + 1
        default: return 1
        }
    }

    /// The streak as of `now`: the stored value if the last solve was today or yesterday, otherwise 0.
    static func displayedStreak(stored: Int, lastSolved: Date?, now: Date, calendar: Calendar = .current) -> Int {
        guard let lastSolved, stored > 0 else { return 0 }
        let days = calendar.dateComponents(
            [.day], from: calendar.startOfDay(for: lastSolved), to: calendar.startOfDay(for: now)
        ).day ?? 0
        return days <= 1 ? stored : 0
    }
}
