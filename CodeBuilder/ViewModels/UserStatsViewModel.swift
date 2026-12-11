//
//  UserStatsViewModel.swift
//  CodeBuilder
//
//  Created by Miro Gohacki on 10/1/24.
//

import Foundation
import FirebaseAuth
import FirebaseFirestore
import Observation
import os

@Observable
@MainActor
final class UserStatsViewModel {
    private(set) var problemsSolved: Int = 0 // total problems solved
    private(set) var streak: Int = 0 // current streak of consecutive days
    private(set) var solvedProblemIDs: [String] = [] { // list of solved problem IDs
        didSet { solvedIDSet = Set(solvedProblemIDs) }
    }
    private(set) var lastSolvedDate: Date?
    @ObservationIgnored private var solvedIDSet: Set<String> = []

    func isSolved(_ problem: Problem) -> Bool {
        solvedIDSet.contains(problem.id.uuidString)
    }

    /// The streak to show today. The stored streak only changes when a problem is solved,
    /// so it's shown as 0 once a full day has passed without a solve.
    var currentStreak: Int {
        StreakCalculator.displayedStreak(stored: streak, lastSolved: lastSolvedDate, now: Date())
    }

    private var db: Firestore { Firestore.firestore() }

    /// The signed-in user whose stats are loaded, set from the auth state.
    @ObservationIgnored private var userID: String?

    // MARK: - Signed-in User

    /// Loads stats for a newly signed-in user, or clears them on sign-out.
    func userDidChange(to newUserID: String?) async {
        guard newUserID != userID else { return }
        userID = newUserID
        problemsSolved = 0
        streak = 0
        solvedProblemIDs = []
        lastSolvedDate = nil
        if newUserID != nil {
            await fetchUserStats()
        }
    }

    // MARK: - Problem Solved Handling

    /// Records a solved problem and updates Firestore.
    func problemSolved(problemID: UUID) async {
        guard let userID else { return }

        let userRef = db.collection("users").document(userID)
        let currentDate = Date()
        let email = Auth.auth().currentUser?.email ?? ""

        do {
            _ = try await db.runTransaction { transaction, errorPointer -> Any? in
                do {
                    let document = try transaction.getDocument(userRef)

                    if let data = document.data() {
                        // update solved problems and streak
                        var existingSolvedProblemIDs = data[FirestoreKeys.solvedProblemIDs] as? [String] ?? []
                        if existingSolvedProblemIDs.contains(problemID.uuidString) {
                            return nil // already solved, no increment
                        }

                        var problemsSolved = data[FirestoreKeys.problemsSolved] as? Int ?? 0
                        let lastSolvedDate = (data[FirestoreKeys.lastProblemSolvedDate] as? Timestamp)?.dateValue()
                        let streak = StreakCalculator.nextStreak(
                            current: data[FirestoreKeys.streak] as? Int ?? 0,
                            lastSolved: lastSolvedDate,
                            now: currentDate
                        )

                        problemsSolved += 1
                        existingSolvedProblemIDs.append(problemID.uuidString)

                        transaction.updateData([
                            FirestoreKeys.problemsSolved: problemsSolved,
                            FirestoreKeys.streak: streak,
                            FirestoreKeys.lastProblemSolvedDate: Timestamp(date: currentDate),
                            FirestoreKeys.solvedProblemIDs: existingSolvedProblemIDs
                        ], forDocument: userRef)
                    } else {
                        // create a new document if it doesn't exist
                        transaction.setData([
                            FirestoreKeys.email: email,
                            FirestoreKeys.problemsSolved: 1,
                            FirestoreKeys.streak: 1,
                            FirestoreKeys.lastProblemSolvedDate: Timestamp(date: currentDate),
                            FirestoreKeys.solvedProblemIDs: [problemID.uuidString]
                        ], forDocument: userRef)
                    }
                } catch {
                    errorPointer?.pointee = error as NSError
                }
                return nil
            }
            await fetchUserStats() // refresh stats
        } catch {
            Logger.app.error("Transaction failed: \(error.localizedDescription)")
        }
    }

    // MARK: - Fetching User Statistics

    /// Fetches user stats from Firestore.
    func fetchUserStats() async {
        guard let userID else { return }
        do {
            let document = try await db.collection("users").document(userID).getDocument()
            // Ignore the result if a different user signed in while it loaded.
            guard userID == self.userID, document.exists, let data = document.data() else { return }
            problemsSolved = data[FirestoreKeys.problemsSolved] as? Int ?? 0
            streak = data[FirestoreKeys.streak] as? Int ?? 0
            solvedProblemIDs = data[FirestoreKeys.solvedProblemIDs] as? [String] ?? []
            lastSolvedDate = (data[FirestoreKeys.lastProblemSolvedDate] as? Timestamp)?.dateValue()
        } catch {
            Logger.app.error("Error fetching user stats: \(error.localizedDescription)")
        }
    }
}
