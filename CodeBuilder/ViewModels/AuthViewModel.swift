import Foundation
import FirebaseAuth
import FirebaseFirestore
import Observation
import os

// MARK: - Firestore Field Keys
// Keys for fields in the Firestore user document
enum FirestoreKeys {
    static let email = "email"
    static let problemsSolved = "problemsSolved"
    static let streak = "streak"
    static let lastProblemSolvedDate = "lastProblemSolvedDate"
    static let solvedProblemIDs = "solvedProblemIDs"
    static let displayName = "displayName"
}

/// A validation or authentication failure with a user-facing message.
struct AuthError: LocalizedError {
    let message: String
    var errorDescription: String? { message }
}

// MARK: - AuthViewModel
@Observable
@MainActor
final class AuthViewModel {
    private(set) var user: User? // Current authenticated user
    private(set) var displayName: String? // Kept separately so profile updates refresh the UI

    /// False until the saved sign-in state has been read at launch, so the
    /// sign-in screen doesn't flash for users who are already signed in.
    private(set) var hasLoadedSession = false

    var isSignedIn: Bool { user != nil }
    var email: String? { user?.email }

    @ObservationIgnored private var authStateListenerHandle: AuthStateDidChangeListenerHandle?

    // MARK: - Listener Management

    /// Starts tracking Firebase sign-in state. Safe to call more than once.
    func startListening() {
        guard authStateListenerHandle == nil else { return }
        setUser(Auth.auth().currentUser)
        hasLoadedSession = true
        authStateListenerHandle = Auth.auth().addStateDidChangeListener { [weak self] _, user in
            // Firebase invokes auth state listeners on the main thread.
            MainActor.assumeIsolated {
                self?.setUser(user)
            }
        }
    }

    private func setUser(_ user: User?) {
        self.user = user
        displayName = user?.displayName
    }

    // MARK: - Authentication Methods
    // Each method throws an error whose localizedDescription is the message to show.
    // The calling view owns the alert, so every error is shown exactly once.

    /// Signs in the user with email and password.
    func signIn(email: String, password: String) async throws {
        let result = try await Auth.auth().signIn(withEmail: email, password: password)
        setUser(result.user)
    }

    /// Emails a password reset link.
    func sendPasswordReset(email: String) async throws {
        guard isValidEmail(email) else {
            throw AuthError(message: "Enter the email address for your account first.")
        }
        try await Auth.auth().sendPasswordReset(withEmail: email)
    }

    /// Signs out the current user.
    func signOut() throws {
        do {
            try Auth.auth().signOut()
            setUser(nil)
        } catch {
            Logger.app.error("Sign out error: \(error.localizedDescription)")
            throw error
        }
    }

    /// Signs up a new user with email, password, and display name.
    func signUp(email: String, password: String, displayName: String) async throws {
        // Input Validation
        guard isValidEmail(email) else {
            throw AuthError(message: "Invalid email format.")
        }
        guard isValidPassword(password) else {
            throw AuthError(message: "Password must be at least 6 characters.")
        }
        guard isValidDisplayName(displayName) else {
            throw AuthError(message: "Display name cannot be empty.")
        }

        let result = try await Auth.auth().createUser(withEmail: email, password: password)
        let changeRequest = result.user.createProfileChangeRequest()
        changeRequest.displayName = displayName
        try await changeRequest.commitChanges()
        setUser(Auth.auth().currentUser)
        await createUserProfileInFirestore()
    }

    /// Permanently deletes the signed-in account and its stats.
    /// Asks for the password every time: Firebase requires a recent sign-in to delete an
    /// account, and re-authenticating first means the stats are never deleted while the
    /// account deletion itself would fail.
    func deleteAccount(password: String) async throws {
        guard let user = Auth.auth().currentUser, let email = user.email else {
            throw AuthError(message: "You're not signed in.")
        }
        let credential = EmailAuthProvider.credential(withEmail: email, password: password)
        try await user.reauthenticate(with: credential)
        try await Firestore.firestore().collection("users").document(user.uid).delete()
        try await user.delete()
        setUser(nil)
    }

    // MARK: - User Profile Management

    /// Creates or updates the user profile in Firestore.
    private func createUserProfileInFirestore() async {
        guard let currentUser = Auth.auth().currentUser else { return }
        let userRef = Firestore.firestore().collection("users").document(currentUser.uid)

        do {
            try await userRef.setData([
                FirestoreKeys.email: currentUser.email ?? "",
                FirestoreKeys.problemsSolved: 0,
                FirestoreKeys.streak: 0,
                FirestoreKeys.lastProblemSolvedDate: Timestamp(date: Date())
            ], merge: true)
        } catch {
            // The account exists and is signed in; the stats document is created on first solve.
            Logger.app.error("Error adding/updating user in Firestore: \(error.localizedDescription)")
        }
    }

    // MARK: - Validation Methods

    /// Validates email format.
    private func isValidEmail(_ email: String) -> Bool {
        let emailRegEx = #"^[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$"#
        let emailPred = NSPredicate(format: "SELF MATCHES %@", emailRegEx)
        return emailPred.evaluate(with: email)
    }

    /// Validates that the password is at least 6 characters long.
    private func isValidPassword(_ password: String) -> Bool {
        password.count >= 6
    }

    /// Validates that the display name is not empty.
    private func isValidDisplayName(_ displayName: String) -> Bool {
        !displayName.trimmingCharacters(in: .whitespaces).isEmpty
    }
}
