//
//  GeneralSettingsView.swift
//  CodeBuilder
//
//  Created by Miro Gohacki on 11/26/24.
//
import SwiftUI

struct GeneralSettingsView: View {
    @Environment(AuthViewModel.self) private var authViewModel // access authentication details
    @Environment(UserStatsViewModel.self) private var userStatsViewModel // access user stats

    var body: some View {
        List {
            // account-related settings section
            Section {
                // link to "About" settings
                NavigationLink(destination: PreferencesView()) {
                    HStack {
                        Image(systemName: "info.square.fill")
                            .foregroundStyle(.gray)
                        Text("About")
                    }
                }
                
                // link to "Language" settings
                NavigationLink(destination: PreferencesView()) {
                    HStack {
                        Image(systemName: "globe")
                            .foregroundStyle(.blue)
                        Text("Language")
                    }
                }
                
                // link to "Notifications" settings
                NavigationLink(destination: PreferencesView()) {
                    HStack {
                        Image(systemName: "bell.badge.fill")
                            .foregroundStyle(.red)
                        Text("Notifications")
                    }
                }
                
                // link to "Sounds & Haptics" settings
                NavigationLink(destination: PreferencesView()) {
                    HStack {
                        Image(systemName: "speaker.wave.3.fill")
                            .foregroundStyle(.pink)
                        Text("Sounds & Haptics")
                    }
                }
                
                // link to "Widgets" settings
                NavigationLink(destination: PreferencesView()) {
                    HStack {
                        Image(systemName: "widget.small")
                            .foregroundStyle(.orange)
                        Text("Widgets")
                    }
                }
            }
        }
        .listStyle(.insetGrouped) // group style for the list
        .navigationTitle("General Settings") // title for the screen
        .navigationBarTitleDisplayMode(.inline) // display title in a compact style
    }
}

#Preview {
    GeneralSettingsView()
        .environment(AuthViewModel())
        .environment(UserStatsViewModel())
}
