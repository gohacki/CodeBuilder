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
                    forumViewModel.startListening()
                }
                // (Re)load stats whenever the signed-in user changes; clear them on sign-out.
                .task(id: authViewModel.user?.uid) {
                    await userStatsViewModel.userDidChange(to: authViewModel.user?.uid)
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
