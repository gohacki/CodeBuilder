// SettingsView.swift
// CodeBuilder
// Created by aaron perkel on 9/26/24.
import SwiftUI

struct SettingsView: View {
    @Environment(AuthViewModel.self) private var authViewModel
    @Environment(UserStatsViewModel.self) private var userStatsViewModel
    @Environment(ProblemsData.self) private var problemsData

    @State private var showingSignOutConfirmation = false
    @State private var showingDeletePrompt = false
    @State private var deletePassword = ""
    @State private var isDeleting = false
    @State private var errorMessage: String?

    private var appVersion: String {
        let info = Bundle.main.infoDictionary
        let version = info?["CFBundleShortVersionString"] as? String ?? "1.0"
        let build = info?["CFBundleVersion"] as? String ?? "1"
        return "\(version) (\(build))"
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    HStack(spacing: 14) {
                        AvatarView(
                            name: authViewModel.displayName ?? "",
                            userID: authViewModel.user?.uid ?? "",
                            size: 56
                        )
                        VStack(alignment: .leading, spacing: 2) {
                            Text(authViewModel.displayName ?? "No Name")
                                .font(.title3.weight(.semibold))
                            Text(verbatim: authViewModel.email ?? "")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .padding(.vertical, 4)
                }

                Section("Progress") {
                    LabeledContent(
                        "Problems Solved",
                        value: "\(problemsData.problems.filter { userStatsViewModel.isSolved($0) }.count) of \(problemsData.problems.count)"
                    )
                    LabeledContent(
                        "Current Streak",
                        value: userStatsViewModel.currentStreak == 1 ? "1 day" : "\(userStatsViewModel.currentStreak) days"
                    )
                }

                Section("About") {
                    LabeledContent("Version", value: appVersion)
                    if let url = URL(string: "https://github.com/gohacki/CodeBuilder") {
                        Link(destination: url) {
                            Label("Source Code", systemImage: "chevron.left.forwardslash.chevron.right")
                        }
                    }
                }

                Section {
                    Button("Sign Out") {
                        showingSignOutConfirmation = true
                    }
                }

                Section {
                    Button("Delete Account", role: .destructive) {
                        deletePassword = ""
                        showingDeletePrompt = true
                    }
                    .disabled(isDeleting)
                } footer: {
                    Text("Permanently deletes your account and your progress. Posts and replies you wrote in the forum stay visible.")
                }
            }
            .navigationTitle("Settings")
            .disabled(isDeleting)
            .overlay {
                if isDeleting {
                    ProgressView("Deleting Account…")
                        .padding()
                        .background(.regularMaterial, in: .rect(cornerRadius: 12))
                }
            }
            .confirmationDialog("Sign out of CodeBuilder?", isPresented: $showingSignOutConfirmation, titleVisibility: .visible) {
                Button("Sign Out", role: .destructive, action: signOut)
            }
            .alert("Delete Account?", isPresented: $showingDeletePrompt) {
                SecureField("Password", text: $deletePassword)
                Button("Delete", role: .destructive, action: deleteAccount)
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("This can't be undone. Enter your password to confirm.")
            }
            .alert("Error", isPresented: Binding(
                get: { errorMessage != nil },
                set: { if !$0 { errorMessage = nil } }
            )) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(errorMessage ?? "")
            }
        }
    }

    private func signOut() {
        do {
            try authViewModel.signOut()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func deleteAccount() {
        let password = deletePassword
        deletePassword = ""
        isDeleting = true
        Task {
            defer { isDeleting = false }
            do {
                try await authViewModel.deleteAccount(password: password)
            } catch {
                errorMessage = error.localizedDescription
            }
        }
    }
}

#Preview {
    SettingsView()
        .environment(AuthViewModel())
        .environment(UserStatsViewModel())
        .environment(ProblemsData())
}
