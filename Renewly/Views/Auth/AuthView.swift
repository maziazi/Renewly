//
//  AuthView.swift
//  Renewly
//

import SwiftUI

struct AuthView: View {
    @Environment(AuthService.self) private var authService

    private enum Mode: String, CaseIterable, Identifiable {
        case signIn = "Sign In"
        case signUp = "Sign Up"
        var id: String { rawValue }
    }

    @State private var mode: Mode = .signIn
    @State private var email = ""
    @State private var password = ""
    @State private var isSubmitting = false
    @State private var errorMessage: String?

    private var isFormValid: Bool { email.contains("@") && password.count >= 8 }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    header

                    Picker("Mode", selection: $mode) {
                        ForEach(Mode.allCases) { Text($0.rawValue).tag($0) }
                    }
                    .pickerStyle(.segmented)

                    VStack(spacing: 16) {
                        TextField("Email", text: $email)
                            .textContentType(.emailAddress)
                            .keyboardType(.emailAddress)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                            .textFieldStyle(.roundedBorder)

                        SecureField("Password (min. 8 characters)", text: $password)
                            .textContentType(mode == .signIn ? .password : .newPassword)
                            .textFieldStyle(.roundedBorder)
                    }

                    InlineErrorText(message: errorMessage)

                    Button {
                        Task { await submit() }
                    } label: {
                        if isSubmitting {
                            ProgressView().frame(maxWidth: .infinity)
                        } else {
                            // .borderedProminent doesn't auto-adjust label
                            // color for a custom tint — force it so this
                            // stays legible once Theme.brand flips light
                            // in dark mode.
                            Text(mode == .signIn ? "Sign In" : "Create Account")
                                .frame(maxWidth: .infinity)
                                .foregroundStyle(Theme.textOnBrand)
                        }
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
                    .disabled(!isFormValid || isSubmitting)
                }
                .padding(24)
                .frame(maxWidth: 420)
            }
            .frame(maxWidth: .infinity)
            .background(Theme.background)
        }
        .tint(Theme.brand)
    }

    private var header: some View {
        VStack(spacing: 8) {
            Image(systemName: "clock.badge.checkmark.fill")
                .font(.system(size: 44))
                .foregroundStyle(Theme.brand)
            Text("Renewly")
                .font(.largeTitle.bold())
            Text("Every deadline, in one place.")
                .font(.subheadline)
                .foregroundStyle(Theme.textSecondary)
        }
        .padding(.top, 32)
    }

    private func submit() async {
        isSubmitting = true
        errorMessage = nil
        defer { isSubmitting = false }

        do {
            if mode == .signIn {
                try await authService.signIn(email: email, password: password)
            } else {
                try await authService.signUp(email: email, password: password)
            }
            Haptics.success()
        } catch {
            errorMessage = error.localizedDescription
            Haptics.error()
        }
    }
}

#Preview {
    AuthView().environment(AuthService())
}
