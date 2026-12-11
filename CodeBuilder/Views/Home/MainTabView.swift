//
//  MainTabView.swift
//  CodeBuilder
//
//  Created by aaron perkel on 11/27/24.
//

import SwiftUI

/// The app's sections. On iPhone they're tabs; on iPad the tab bar can become a sidebar.
enum AppTab: Hashable {
    case home, problems, daily, forum, settings
}

struct MainTabView: View {
    @State private var selection: AppTab = .home

    var body: some View {
        TabView(selection: $selection) {
            Tab("Home", systemImage: "house", value: .home) {
                HomeView(selectTab: { selection = $0 })
            }

            Tab("Problems", systemImage: "list.bullet.rectangle", value: .problems) {
                NavigationStack {
                    ProblemsView()
                }
            }

            Tab("Daily", systemImage: "calendar", value: .daily) {
                DailyChallengeView()
            }

            Tab("Forum", systemImage: "bubble.left.and.bubble.right", value: .forum) {
                ForumView()
            }

            Tab("Settings", systemImage: "gearshape", value: .settings) {
                SettingsView()
            }
        }
        .tabViewStyle(.sidebarAdaptable)
    }
}

#Preview {
    MainTabView()
        .environment(AuthViewModel())
        .environment(UserStatsViewModel())
        .environment(ProblemsData())
        .environment(ForumViewModel())
}
