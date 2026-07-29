//
//  ProfileView.swift
//  Renewly
//

import SwiftUI

struct ProfileView: View {
    @Environment(AuthService.self) private var authService
    @State private var showingSignOutConfirmation = false
    @State private var itemsViewModel = ItemListViewModel()

    private var urgentCount: Int {
        itemsViewModel.items.filter { $0.urgency == .urgent }.count
    }

    private var topCategoryName: String? {
        let counts = Dictionary(grouping: itemsViewModel.items, by: \.categoryName)
            .mapValues(\.count)
        return counts.max { $0.value < $1.value }?.key
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    header

                    if itemsViewModel.items.isEmpty {
                        Text("Scan your first document to see your stats here.")
                            .font(.footnote)
                            .foregroundStyle(Theme.textSecondary)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 20)
                    } else {
                        HStack(spacing: 12) {
                            TicketStatCard(value: "\(itemsViewModel.items.count)", label: "Tracked")
                            TicketStatCard(value: "\(urgentCount)", label: "Urgent now")
                            TicketStatCard(value: topCategoryName ?? "—", label: "Top category")
                        }
                    }

                    VStack(alignment: .leading, spacing: 12) {
                        Text("About").font(.footnote.weight(.semibold)).foregroundStyle(Theme.textSecondary)
                        VStack(spacing: 0) {
                            LabeledContent("Version", value: Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0")
                                .padding(14)
                        }
                        .background(Theme.surface, in: RoundedRectangle(cornerRadius: Theme.Radius.card))
                        .overlay(
                            RoundedRectangle(cornerRadius: Theme.Radius.card)
                                .strokeBorder(Theme.surfaceBorder, lineWidth: 1)
                        )
                    }

                    if let user = authService.currentUser {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Account").font(.footnote.weight(.semibold)).foregroundStyle(Theme.textSecondary)
                            LabeledContent("Email", value: user.email)
                                .padding(14)
                                .background(Theme.surface, in: RoundedRectangle(cornerRadius: Theme.Radius.card))
                        }
                    }

                    Button("Sign Out", role: .destructive) { showingSignOutConfirmation = true }
                        .padding(.top, 8)
                }
                .padding(20)
            }
            .background(Theme.background)
            .navigationTitle("Profile")
            .navigationBarTitleDisplayMode(.inline)
            .tint(Theme.brand)
            .task { await itemsViewModel.load() }
            .confirmationDialog("Sign out of Renewly?", isPresented: $showingSignOutConfirmation, titleVisibility: .visible) {
                Button("Sign Out", role: .destructive) {
                    Haptics.impact()
                    authService.signOut()
                }
                Button("Cancel", role: .cancel) {}
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(authService.currentUser?.email ?? "Your Documents")
                .font(.largeTitle.bold())
                .foregroundStyle(Theme.textPrimary)
            Text("Every deadline, in one place.")
                .font(.subheadline)
                .foregroundStyle(Theme.textSecondary)
        }
    }
}

#Preview {
    ProfileView().environment(AuthService())
}
