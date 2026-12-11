// Views/Authentication/SignInView.swift

import SwiftUI

struct SignInView: View {
    @Environment(AuthViewModel.self) private var authViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var email = ""
    @State private var password = ""
    @State private var showingSignUp = false
    @State private var errorMessage: String? // the error being shown, if any

    var body: some View {
        VStack {
            Spacer()

            Image("Logo")
                .resizable()
                .scaledToFit()
                .frame(width: 150, height: 150)
                .clipShape(.rect(cornerRadius: 40))

            Text("CodeBuilder")
                .font(.largeTitle)
                .bold()
                .padding(.bottom, 20)

            // Custom input fields
            VStack(spacing: 16) {
                TextField("Email", text: $email)
                    .keyboardType(.emailAddress)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .padding()
                    .background(Color(.quaternarySystemFill))
                    .clipShape(.rect(cornerRadius: 10))
                    .padding(.horizontal)

                SecureField("Password", text: $password)
                    .padding()
                    .background(Color(.quaternarySystemFill))
                    .clipShape(.rect(cornerRadius: 10))
                    .padding(.horizontal)
            }
            .padding(.bottom, 20)

            Button("Sign In") {
                Task {
                    do {
                        try await authViewModel.signIn(email: email, password: password)
                        email = ""
                        password = ""
                    } catch {
                        errorMessage = error.localizedDescription
                    }
                }
            }
            .buttonStyle(.borderedProminent)
            .clipShape(.rect(cornerRadius: 10))
            .padding(.horizontal)
            .padding(.bottom, 10)

            Spacer()

            HStack {
                Text("Don't have an account?")
                    .foregroundStyle(.secondary)
                Button {
                    showingSignUp = true
                } label: {
                    Text("Sign Up")
                        .bold()
                }
            }
            .padding(.bottom, 20)
        }
        .navigationTitle("Sign In")
        .navigationBarTitleDisplayMode(.inline)
        .applyBackgroundGradient()
        .alert("Error", isPresented: Binding(
            get: { errorMessage != nil },
            set: { if !$0 { errorMessage = nil } } // clear when dismissed
        )) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(errorMessage ?? "")
        }
        .onChange(of: authViewModel.isSignedIn) { _, isSignedIn in
            if isSignedIn {
                dismiss()
            }
        }
        .sheet(isPresented: $showingSignUp) {
            SignUpView()
        }
    }
}

#Preview {
    SignInView()
        .environment(AuthViewModel())
}
