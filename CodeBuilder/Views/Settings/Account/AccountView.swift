//
//  AccountView.swift
//  CodeBuilder
//
//  Created by Miro Gohacki on 9/24/24.
//

import SwiftUI

struct AccountView: View {
    @Environment(AuthViewModel.self) private var authViewModel
    @Environment(UserStatsViewModel.self) private var userStatsViewModel
    @State private var signOutError: String?

    var body: some View {
        NavigationStack {
                VStack(spacing: 12) {
                    Image(systemName: "person.fill")
                        .resizable()
                        .frame(width: 70, height: 70)
                        .foregroundStyle(.blue)
                        .padding(.top, 25)

                    VStack(spacing: 2) {
                        Text(authViewModel.displayName ?? "No Name")
                            .font(.system(size: 28, weight: .semibold))
                        Text(verbatim: authViewModel.email ?? "No Email")
                            .font(.system(size: 18))
                            .foregroundStyle(.gray)
                        
                        // show how many problems the user has solved
                        Text("Problems Solved: \(userStatsViewModel.problemsSolved)")
                            .font(.system(size: 18))
                            .foregroundStyle(.blue)
                            .padding(.top, 5)
                    }

                    List {
                        Section {
                            NavigationLink(destination: Text("Personal Information")) {
                                HStack {
                                    Image(systemName: "person.text.rectangle.fill")
                                        .foregroundStyle(.blue)
                                    Text("Personal Information")
                                }
                            }
                            NavigationLink(destination: Text("Subscription Info")) {
                                HStack {
                                    Image(systemName: "plus.arrow.trianglehead.clockwise")
                                        .foregroundStyle(.blue)
                                    Text("Subscriptions")
                                }
                            }
                        }
                        
                        Section {
                            // logs the user out
                            Button {
                                do {
                                    try authViewModel.signOut()
                                } catch {
                                    signOutError = error.localizedDescription
                                }
                            } label: {
                                Text("Sign Out")
                                    .frame(maxWidth: .infinity)
                                    .foregroundStyle(.red)
                            }
                        }
                    }
                    .listStyle(.insetGrouped)
                }
                .navigationTitle("CodeBuilder Account")
                .navigationBarTitleDisplayMode(.inline)
                .scrollContentBackground(.hidden)
                .alert("Error", isPresented: Binding(
                    get: { signOutError != nil },
                    set: { if !$0 { signOutError = nil } }
                )) {
                    Button("OK", role: .cancel) {}
                } message: {
                    Text(signOutError ?? "")
                }
            }
            .applyBackgroundGradient()
    }
}

#Preview {
    AccountView()
        .environment(AuthViewModel())
        .environment(UserStatsViewModel())
}
