// SettingsView.swift
// CodeBuilder
// Created by aaron perkel on 9/26/24.
import SwiftUI

struct SettingsView: View {
    var body: some View {
        NavigationStack {
            SettingsContentView() // loads the main settings content
                .navigationTitle("Settings")
                .navigationBarTitleDisplayMode(.large)
                .applyBackgroundGradient()
        }
        .applyBackgroundGradient()
    }
}

// reusable view for each settings option
struct SettingsOptionView: View {
    var title: String
    var subtitle: String
    var iconName: String
    var iconColor: Color
    var destination: MenuItem.Destination
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        NavigationLink {
            destinationView
        } label: {
            HStack(spacing: 16) {
                Image(systemName: iconName)
                    .font(.system(size: 24))
                    .foregroundStyle(.white)
                    .frame(width: 60, height: 60)
                    .background(iconColor)
                    .clipShape(RoundedRectangle(cornerRadius: 12))

                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.headline)
                        .foregroundStyle(.primary)
                    Text(subtitle)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                Spacer()
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color(UIColor.secondarySystemBackground))
                    .shadow(
                        color: Color.black.opacity(colorScheme == .dark ? 0.3 : 0.1),
                        radius: 8, x: 0, y: 4
                    )
            )
        }
    }

    @ViewBuilder
    private var destinationView: some View {
        switch destination {
        case .account:
            AccountView()
        case .general:
            GeneralSettingsView()
        }
    }
}

#Preview {
    SettingsView()
        .environment(AuthViewModel())
        .environment(UserStatsViewModel())
}
