// CodeBuilderApp.swift
import SwiftUI

// sets entry point for the app
@main
struct CodeBuilderApp: App {
    // set up app delegate for firebase integration
    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    // App-wide models, created once and injected into the environment.
    // Their initializers don't touch Firebase, which is configured in AppDelegate.
    @State private var authViewModel = AuthViewModel()
    @State private var userStatsViewModel = UserStatsViewModel()
    @State private var problemsData = ProblemsData()
    @State private var forumViewModel = ForumViewModel()

    var body: some Scene {
        WindowGroup {
            SplashScreenView()
                .task {
                    authViewModel.startListening()
                    forumViewModel.startListening()
                    await userStatsViewModel.fetchUserStats()
                }
                .environment(authViewModel)
                .environment(userStatsViewModel)
                .environment(problemsData)
                .environment(forumViewModel)
        }
    }
}
