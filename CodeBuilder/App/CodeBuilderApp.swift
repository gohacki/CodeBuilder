// CodeBuilderApp.swift
import SwiftUI

// sets entry point for the app
@main
struct CodeBuilderApp: App {
    // set up app delegate for firebase integration
    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    @Environment(\.scenePhase) private var scenePhase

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
                }
                // Follow the signed-in user: forum listeners run only while signed in,
                // and stats (re)load for each user and clear on sign-out.
                .task(id: authViewModel.user?.uid) {
                    let userID = authViewModel.user?.uid
                    forumViewModel.userDidChange(to: userID)
                    await userStatsViewModel.userDidChange(to: userID)
                }
                // Pick a new daily problem when the app comes back on a new day.
                .onChange(of: scenePhase) { _, phase in
                    if phase == .active {
                        problemsData.refreshDailyProblem()
                    }
                }
                .environment(authViewModel)
                .environment(userStatsViewModel)
                .environment(problemsData)
                .environment(forumViewModel)
        }
    }
}
