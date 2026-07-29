//
//  ProfileView.swift
//  Renewly
//

import SwiftUI

struct ProfileView: View {
    @Environment(AuthService.self) private var authService
    @State private var showingSignOutConfirmation = false

    var body: some View {
        NavigationStack {
            List {
                if let user = authService.currentUser {
                    Section {
                        LabeledContent("Email", value: user.email)
                    } header: {
                        Text("Account").foregroundStyle(Theme.textSecondary)
                    }
                }

                Section {
                    Button("Sign Out", role: .destructive) { showingSignOutConfirmation = true }
                }
            }
            .navigationTitle("Profile")
            .tint(Theme.brand)
            .confirmationDialog("Sign out of Renewly?", isPresented: $showingSignOutConfirmation, titleVisibility: .visible) {
                Button("Sign Out", role: .destructive) {
                    Haptics.impact()
                    authService.signOut()
                }
                Button("Cancel", role: .cancel) {}
            }
        }
    }
}

#Preview {
    ProfileView().environment(AuthService())
}
