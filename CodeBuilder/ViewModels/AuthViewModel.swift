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

// MARK: - AuthViewModel
@Observable
@MainActor
final class AuthViewModel {
    private(set) var user: User? // Current authenticated user
    private(set) var displayName: String? // Kept separately so profile updates refresh the UI
    var authErrorMessage: String? // Holds any authentication errors for UI

    var isSignedIn: Bool { user != nil }
    var email: String? { user?.email }

    @ObservationIgnored private var authStateListenerHandle: AuthStateDidChangeListenerHandle?

    // MARK: - Listener Management

    /// Starts tracking Firebase sign-in state. Safe to call more than once.
    func startListening() {
        guard authStateListenerHandle == nil else { return }
        setUser(Auth.auth().currentUser)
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

    /// Signs in the user with email and password.
    @discardableResult
    func signIn(email: String, password: String) async -> Bool {
        do {
            let result = try await Auth.auth().signIn(withEmail: email, password: password)
            setUser(result.user)
            return true
        } catch {
            authErrorMessage = error.localizedDescription
            return false
        }
    }

    /// Signs out the current user.
    func signOut() {
        do {
            try Auth.auth().signOut()
            setUser(nil)
            authErrorMessage = nil
        } catch {
            Logger.app.error("Sign out error: \(error.localizedDescription)")
            authErrorMessage = error.localizedDescription
        }
    }

    /// Signs up a new user with email, password, and display name.
    @discardableResult
    func signUp(email: String, password: String, displayName: String) async -> Bool {
        // Input Validation
        guard isValidEmail(email) else {
            authErrorMessage = "Invalid email format."
            return false
        }

        guard isValidPassword(password) else {
            authErrorMessage = "Password must be at least 6 characters."
            return false
        }

        guard isValidDisplayName(displayName) else {
            authErrorMessage = "Display name cannot be empty."
            return false
        }

        do {
            let result = try await Auth.auth().createUser(withEmail: email, password: password)
            let changeRequest = result.user.createProfileChangeRequest()
            changeRequest.displayName = displayName
            try await changeRequest.commitChanges()
            setUser(Auth.auth().currentUser)
            await createUserProfileInFirestore()
            return true
        } catch {
            Logger.app.error("Sign up error: \(error.localizedDescription)")
            authErrorMessage = error.localizedDescription
            return false
        }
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
            Logger.app.error("Error adding/updating user in Firestore: \(error.localizedDescription)")
            authErrorMessage = "Failed to create user profile."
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
