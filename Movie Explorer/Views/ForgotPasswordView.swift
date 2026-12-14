//
//  ForgotPasswordView.swift
//  Movie Explorer
//

import SwiftUI

struct ForgotPasswordView: View {

    @EnvironmentObject var auth: AuthViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var email: String
    @State private var password = ""
    @State private var confirm = ""
    @State private var showSuccess = false

    init(email: String = "") {
        _email = State(initialValue: email)
    }

    var body: some View {
        AuthScaffold(
            icon: "lock.rotation",
            title: "Forgot Password",
            subtitle: "Set a new password for your account",
            onBack: { dismiss() }
        ) {

            CustomTextField(icon: "envelope", placeholder: "Email",
                            text: $email, keyboard: .emailAddress)

            CustomTextField(icon: "lock", placeholder: "New password (min 6 characters)",
                            text: $password, isSecure: true)

            VStack(alignment: .leading, spacing: 6) {
                CustomTextField(icon: "lock.rotation", placeholder: "Confirm new password",
                                text: $confirm, isSecure: true)

                if !confirm.isEmpty && confirm != password {
                    Text("Passwords don't match")
                        .font(.caption)
                        .foregroundStyle(.red)
                        .padding(.leading, 16)
                }
            }

            PrimaryButton(title: "Reset Password") {
                Task {
                    if await auth.resetPassword(email: email,
                                                newPassword: password,
                                                confirm: confirm) {
                        showSuccess = true
                    }
                }
            }
            .padding(.top, 6)
        }
        .navigationBarBackButtonHidden(true)
        .navigationBarHidden(true)
        .customAlert(
            isPresented: $showSuccess,
            icon: "checkmark.circle.fill",
            iconColor: .green,
            title: "Password Updated",
            message: "Log in with your new password.",
            primaryTitle: "OK",
            primaryAction: { dismiss() }
        )
    }
}

struct ForgotPasswordView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationStack {
            ForgotPasswordView()
                .environmentObject(AuthViewModel())
        }
    }
}
