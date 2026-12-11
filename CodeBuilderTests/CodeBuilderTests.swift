//
//  CodeBuilderTests.swift
//  CodeBuilderTests
//
//  Created by Miro Gohacki on 9/24/24.
//

import Foundation
import Testing
@testable import CodeBuilder

// MARK: - Helpers

private var utcCalendar: Calendar {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = TimeZone(identifier: "UTC")!
    return calendar
}

private func date(_ string: String) -> Date {
    // e.g. "2026-12-10T23:50:00Z"
    try! Date(string, strategy: .iso8601)
}

private func makeProblem(available: [String], solution: [String]) -> Problem {
    Problem(
        id: UUID(),
        title: "Test",
        description: "",
        difficulty: .easy,
        articleTitle: "Hello World",
        availableBlocks: available,
        correctSolution: solution
    )
}

// MARK: - Solution check

struct SolutionCheckTests {
    let problem = makeProblem(
        available: ["}", "func f() {", "print(1)", "}"],
        solution: ["func f() {", "print(1)", "}", "}"]
    )

    @Test func correctArrangementSolves() {
        #expect(problem.isSolved(by: ["func f() {", "print(1)", "}", "}"]))
    }

    @Test func wrongOrderDoesNotSolve() {
        #expect(!problem.isSolved(by: ["print(1)", "func f() {", "}", "}"]))
    }

    @Test func emptySlotDoesNotSolve() {
        #expect(!problem.isSolved(by: ["func f() {", "print(1)", "}", nil]))
    }

    @Test func duplicateLinesGetDistinctBlocks() {
        let blocks = problem.makeBlocks()
        #expect(blocks.map(\.text) == problem.availableBlocks)
        #expect(Set(blocks.map(\.id)).count == blocks.count)
    }
}

// MARK: - Line feedback and indentation

struct LineFeedbackTests {
    let problem = makeProblem(
        available: ["}", "func f() {", "print(1)"],
        solution: ["func f() {", "print(1)", "}"]
    )

    @Test func marksEachLine() {
        #expect(problem.lineResults(for: ["func f() {", "}", "print(1)"]) == [true, false, false])
        #expect(problem.lineResults(for: ["func f() {", "print(1)", nil]) == [true, true, false])
    }

    @Test func indentsBetweenBraces() {
        let lines: [String?] = ["func f() {", "for x in xs {", "print(x)", "}", "return 1", "}"]
        #expect(Problem.indentLevels(for: lines) == [0, 1, 2, 1, 1, 0])
    }

    @Test func indentHandlesElseAndEmptySlots() {
        let lines: [String?] = ["if a {", nil, "} else {", "b()", "}"]
        #expect(Problem.indentLevels(for: lines) == [0, 1, 0, 1, 0])
    }

    @Test func strayClosingBraceDoesNotGoNegative() {
        #expect(Problem.indentLevels(for: ["}", "x"]) == [0, 0])
    }
}

// MARK: - Block categories

struct BlockCategoryTests {
    @Test(arguments: [
        ("func greet() {", BlockCategory.initialization),
        ("let x = 5", .initialization),
        ("var total = 0", .initialization),
        ("for i in 0..<n {", .controlFlow),
        ("if x > 0 {", .controlFlow),
        ("return result", .controlFlow),
        ("print(\"Hello World\")", .functions),
        ("format(value)", .functions), // contains "for" but not as a word
        ("letters.append(c)", .functions), // contains "let" but not as a word
        ("}", .functions),
    ])
    func categorizesByWholeWords(block: String, expected: BlockCategory) {
        #expect(BlockCategory.category(for: block) == expected)
    }
}

// MARK: - Streak

struct StreakTests {
    let calendar = utcCalendar

    @Test func firstSolveStartsAtOne() {
        #expect(StreakCalculator.nextStreak(current: 0, lastSolved: nil, now: date("2026-12-10T12:00:00Z"), calendar: calendar) == 1)
    }

    @Test func sameDayKeepsStreakButAtLeastOne() {
        let last = date("2026-12-10T08:00:00Z")
        let now = date("2026-12-10T22:00:00Z")
        #expect(StreakCalculator.nextStreak(current: 4, lastSolved: last, now: now, calendar: calendar) == 4)
        #expect(StreakCalculator.nextStreak(current: 0, lastSolved: last, now: now, calendar: calendar) == 1)
    }

    @Test func nextCalendarDayIncrementsEvenUnder24Hours() {
        let last = date("2026-12-10T23:50:00Z")
        let now = date("2026-12-11T00:10:00Z")
        #expect(StreakCalculator.nextStreak(current: 2, lastSolved: last, now: now, calendar: calendar) == 3)
    }

    @Test func nextCalendarDayIncrementsEvenOver24Hours() {
        let last = date("2026-12-10T00:05:00Z")
        let now = date("2026-12-11T23:55:00Z")
        #expect(StreakCalculator.nextStreak(current: 2, lastSolved: last, now: now, calendar: calendar) == 3)
    }

    @Test func gapResetsToOne() {
        let last = date("2026-12-10T12:00:00Z")
        let now = date("2026-12-12T12:00:00Z")
        #expect(StreakCalculator.nextStreak(current: 9, lastSolved: last, now: now, calendar: calendar) == 1)
    }
}

struct DisplayedStreakTests {
    let calendar = utcCalendar

    @Test func showsStreakThroughTheNextDay() {
        let last = date("2026-12-10T12:00:00Z")
        #expect(StreakCalculator.displayedStreak(stored: 3, lastSolved: last, now: date("2026-12-10T20:00:00Z"), calendar: calendar) == 3)
        #expect(StreakCalculator.displayedStreak(stored: 3, lastSolved: last, now: date("2026-12-11T23:00:00Z"), calendar: calendar) == 3)
    }

    @Test func showsZeroAfterAMissedDay() {
        let last = date("2026-12-10T12:00:00Z")
        #expect(StreakCalculator.displayedStreak(stored: 3, lastSolved: last, now: date("2026-12-12T01:00:00Z"), calendar: calendar) == 0)
    }

    @Test func showsZeroWithoutASolve() {
        #expect(StreakCalculator.displayedStreak(stored: 0, lastSolved: date("2026-12-10T12:00:00Z"), now: date("2026-12-10T13:00:00Z"), calendar: calendar) == 0)
        #expect(StreakCalculator.displayedStreak(stored: 2, lastSolved: nil, now: date("2026-12-10T13:00:00Z"), calendar: calendar) == 0)
    }
}

// MARK: - Daily problem selection

struct DailyProblemTests {
    let calendar = utcCalendar
    let problems = [
        makeProblem(available: ["a"], solution: ["a"]),
        makeProblem(available: ["b"], solution: ["b"]),
    ]

    @Test func keepsStoredProblemOnSameDay() {
        let stored = ProblemsData.storedDailyProblem(
            in: problems,
            storedID: problems[1].id,
            storedDate: date("2026-12-10T00:00:00Z"),
            now: date("2026-12-10T21:00:00Z"),
            calendar: calendar
        )
        #expect(stored?.id == problems[1].id)
    }

    @Test func picksAgainOnNewDay() {
        let stored = ProblemsData.storedDailyProblem(
            in: problems,
            storedID: problems[1].id,
            storedDate: date("2026-12-10T00:00:00Z"),
            now: date("2026-12-11T00:01:00Z"),
            calendar: calendar
        )
        #expect(stored == nil)
    }

    @Test func picksAgainWhenStoredProblemIsMissing() {
        let stored = ProblemsData.storedDailyProblem(
            in: problems,
            storedID: UUID(),
            storedDate: date("2026-12-10T00:00:00Z"),
            now: date("2026-12-10T12:00:00Z"),
            calendar: calendar
        )
        #expect(stored == nil)
    }

    @Test func picksWhenNothingStored() {
        let stored = ProblemsData.storedDailyProblem(
            in: problems, storedID: nil, storedDate: nil, now: Date(), calendar: calendar
        )
        #expect(stored == nil)
    }
}

// MARK: - Bundled problems.json

@MainActor
struct ProblemsFileTests {
    let problems: [Problem]

    init() throws {
        let url = try #require(Bundle.main.url(forResource: "problems", withExtension: "json"))
        problems = try JSONDecoder().decode([Problem].self, from: Data(contentsOf: url))
    }

    @Test func decodesAllProblems() {
        #expect(problems.count == 18)
        #expect(Set(problems.map(\.id)).count == problems.count)
    }

    @Test func everySolutionUsesExactlyTheAvailableBlocks() {
        for problem in problems {
            #expect(problem.availableBlocks.sorted() == problem.correctSolution.sorted(), "\(problem.title)")
        }
    }

    @Test func everyArticleExists() {
        for problem in problems {
            #expect(MarkdownArticleView.loadMarkdown(for: problem.articleTitle) != nil, "\(problem.articleTitle)")
        }
    }
}

// MARK: - Avatar colors

struct UserColorTests {
    @Test func colorIndexIsStable() {
        // Sum of UTF-8 bytes of "abc" is 97 + 98 + 99 = 294; 294 % 10 = 4.
        #expect(UserColor.colorIndex(for: "abc") == 4)
        #expect(UserColor.colorIndex(for: "user-123") == UserColor.colorIndex(for: "user-123"))
    }
}
