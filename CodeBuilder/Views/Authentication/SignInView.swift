// Views/Authentication/SignInView.swift

import SwiftUI

struct SignInView: View {
    private enum Field { case email, password }

    @Environment(AuthViewModel.self) private var authViewModel
    @State private var email = ""
    @State private var password = ""
    @State private var showingSignUp = false
    @State private var isWorking = false
    @State private var errorMessage: String? // the error being shown, if any
    @State private var infoMessage: String?
    @FocusState private var focusedField: Field?

    var body: some View {
        ScrollView {
            VStack(spacing: 32) {
                AppLogoHeader(title: "CodeBuilder", subtitle: "Practice for coding interviews, one block at a time.")
                    .padding(.top, 60)

                VStack(spacing: 12) {
                    TextField("Email", text: $email)
                        .keyboardType(.emailAddress)
                        .textContentType(.username)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .focused($focusedField, equals: .email)
                        .submitLabel(.next)
                        .onSubmit { focusedField = .password }
                        .authFieldStyle()

                    SecureField("Password", text: $password)
                        .textContentType(.password)
                        .focused($focusedField, equals: .password)
                        .submitLabel(.go)
                        .onSubmit(signIn)
                        .authFieldStyle()

                    HStack {
                        Spacer()
                        Button("Forgot Password?", action: resetPassword)
                            .font(.footnote)
                    }
                }

                Button(action: signIn) {
                    Group {
                        if isWorking {
                            ProgressView()
                        } else {
                            Text("Sign In")
                        }
                    }
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .buttonBorderShape(.capsule)
                .controlSize(.large)
                .disabled(isWorking || email.isEmpty || password.isEmpty)

                HStack(spacing: 4) {
                    Text("Don't have an account?")
                        .foregroundStyle(.secondary)
                    Button("Sign Up") {
                        showingSignUp = true
                    }
                    .bold()
                }
                .font(.subheadline)
            }
            .padding(.horizontal, 24)
            .frame(maxWidth: 440)
            .frame(maxWidth: .infinity)
        }
        .scrollDismissesKeyboard(.interactively)
        .background(Color(.systemGroupedBackground))
        .alert("Couldn't Sign In", isPresented: Binding(
            get: { errorMessage != nil },
            set: { if !$0 { errorMessage = nil } } // clear when dismissed
        )) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(errorMessage ?? "")
        }
        .alert("Check Your Email", isPresented: Binding(
            get: { infoMessage != nil },
            set: { if !$0 { infoMessage = nil } }
        )) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(infoMessage ?? "")
        }
        .sheet(isPresented: $showingSignUp) {
            SignUpView()
        }
    }

    private func signIn() {
        guard !email.isEmpty, !password.isEmpty, !isWorking else { return }
        isWorking = true
        Task {
            defer { isWorking = false }
            do {
                try await authViewModel.signIn(email: email.trimmingCharacters(in: .whitespaces), password: password)
                password = ""
            } catch {
                errorMessage = error.localizedDescription
            }
        }
    }

    private func resetPassword() {
        let address = email.trimmingCharacters(in: .whitespaces)
        Task {
            do {
                try await authViewModel.sendPasswordReset(email: address)
                infoMessage = "If an account exists for \(address), we sent a link to reset its password."
            } catch {
                errorMessage = error.localizedDescription
            }
        }
    }
}

#Preview {
    SignInView()
        .environment(AuthViewModel())
}
