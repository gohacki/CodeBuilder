//
//  MainTabView.swift
//  CodeBuilder
//
//  Created by aaron perkel on 11/27/24.
//

import SwiftUI

struct MainTabView: View {
    var body: some View {
        TabView {
            // home screen tab
            HomeView()
                .tabItem {
                    Label("Home", systemImage: "house.fill")
                }
            
            // problems list tab
            NavigationStack {
                ProblemsView()
            }
            .tabItem {
                Label("Problems", systemImage: "list.number")
            }
            
            // daily challenge tab
            DailyChallengeView()
                .tabItem {
                    Label("Daily Challenge", systemImage: "star.fill")
                }
            
            // forum screen tab
            ForumView()
                .tabItem {
                    Label("Forum", systemImage: "paperplane.fill")
                }
            
            // settings screen tab
            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gearshape.fill")
                }
        }
    }
}

#Preview {
    MainTabView()
        .environment(AuthViewModel())
        .environment(UserStatsViewModel())
        .environment(ProblemsData())
        .environment(ForumViewModel())
}
