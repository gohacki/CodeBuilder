// ContentView.swift
import SwiftUI

struct ContentView: View {
    @Environment(AuthViewModel.self) private var authViewModel

    var body: some View {
        Group {
            if !authViewModel.hasLoadedSession {
                Color(.systemBackground)
                    .ignoresSafeArea()
            } else if authViewModel.isSignedIn {
                MainTabView()
                    .transition(.opacity)
            } else {
                SignInView()
                    .transition(.opacity)
            }
        }
        .animation(.default, value: authViewModel.isSignedIn)
    }
}

#Preview {
    ContentView()
        .environment(AuthViewModel())
        .environment(UserStatsViewModel())
        .environment(ProblemsData())
        .environment(ForumViewModel())
}
