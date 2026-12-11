// Views/Authentication/SignUpView.swift

import SwiftUI

struct SignUpView: View {
    @Environment(AuthViewModel.self) private var authViewModel // authentication logic
    @Environment(\.dismiss) private var dismiss // dismisses the view
    @State private var email = "" // user input: email
    @State private var password = "" // user input: password
    @State private var displayName = "" // user input: display name
    @State private var showingAlert = false // tracks if alert is shown
    @State private var alertMessage = "" // message to display in the alert

    var body: some View {
        NavigationStack {
            VStack {
                Spacer()

                // app logo
                Image("Logo")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 150, height: 150)
                    .clipShape(.rect(cornerRadius: 40))

                Text("Create Account")
                    .font(.largeTitle)
                    .bold()
                    .padding(.bottom, 20)

                // input fields
                VStack(spacing: 16) {
                    TextField("Display Name", text: $displayName)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .padding()
                        .background(Color(.quaternarySystemFill))
                        .clipShape(.rect(cornerRadius: 10))
                        .padding(.horizontal)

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

                // sign-up button
                Button("Sign Up") {
                    Task {
                        if await authViewModel.signUp(email: email, password: password, displayName: displayName) {
                            email = ""
                            password = ""
                            displayName = ""
                        } else {
                            alertMessage = authViewModel.authErrorMessage ?? "An unknown error occurred."
                            showingAlert = true
                        }
                    }
                }
                .buttonStyle(.borderedProminent)
                .clipShape(.rect(cornerRadius: 10))
                .padding(.horizontal)
                .padding(.bottom, 10)

                Spacer()
            }
            .navigationTitle("Sign Up")
            .navigationBarTitleDisplayMode(.inline)
            // alert for error messages
            .alert("Error", isPresented: $showingAlert) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(alertMessage)
            }
            // listens for errors from the authViewModel
            .onChange(of: authViewModel.authErrorMessage) { _, errorMessage in
                if errorMessage != nil {
                    showingAlert = true
                }
            }
            // automatically dismisses the view when the user is signed in
            .onChange(of: authViewModel.isSignedIn) { _, isSignedIn in
                if isSignedIn {
                    dismiss()
                }
            }
        }
        .applyBackgroundGradient()
    }
}

#Preview {
    SignUpView()
        .environment(AuthViewModel())
}
