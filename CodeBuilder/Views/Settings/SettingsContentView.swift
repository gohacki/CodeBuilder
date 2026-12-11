//
//  SettingsContentView.swift
//  CodeBuilder
//
//  Created by aaron perkel on 11/27/24.
//

import SwiftUI

struct SettingsContentView: View {
    @Environment(AuthViewModel.self) private var authViewModel

    // settings menu items
    var settingsItems: [MenuItem] {
        [
            MenuItem(
                title: authViewModel.displayName ?? "No Name",
                subtitle: "Account, CodeBuilder+, and more",
                iconName: "person.fill",
                color: .blue,
                destination: .account
            ),
            MenuItem(
                title: "General",
                subtitle: "Customize app settings",
                iconName: "gear",
                color: .gray,
                destination: .general
            )
        ]
    }

    var body: some View {
        VStack(spacing: 20) {
            // settings options
            VStack(spacing: 16) {
                ForEach(settingsItems) { item in
                    SettingsOptionView(
                        title: item.title,
                        subtitle: item.subtitle ?? "",
                        iconName: item.iconName,
                        iconColor: item.color,
                        destination: item.destination
                    )
                }
            }
            .padding(.horizontal)
            .padding(.top, 10)

            Spacer()
        }
    }
}
