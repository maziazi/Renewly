//
//  ItemDetailView.swift
//  Renewly
//

import SwiftUI

struct ItemDetailView: View {
    let item: TrackableItem
    @State private var showingWalletPreview = false

    var body: some View {
        List {
            Section {
                headerCard.listRowInsets(EdgeInsets())
            }
            .listRowBackground(Color.clear)

            Section {
                Button {
                    Haptics.impact()
                    showingWalletPreview = true
                } label: {
                    Label("Add to Wallet", systemImage: "wallet.pass.fill")
                        .frame(maxWidth: .infinity)
                        // `.borderedProminent` doesn't auto-adjust label
                        // color for a custom tint — it stays white even
                        // once `Theme.brand` flips light in dark mode.
                        .foregroundStyle(Theme.textOnBrand)
                }
                .buttonStyle(.borderedProminent)
                .tint(Theme.brand)
                .listRowInsets(EdgeInsets(top: 4, leading: 4, bottom: 12, trailing: 4))
                .listRowBackground(Color.clear)
            }

            Section {
                LabeledContent("Category") {
                    HStack(spacing: 6) {
                        Image(systemName: item.categoryIconSymbol)
                        Text(item.categoryName)
                    }
                }
                .listRowSeparator(.visible)

                LabeledContent("Due date", value: item.dueDate.formatted(.dateTime.day().month(.wide).year()))
                    .listRowSeparator(.visible)

                if let daysBefore = item.daysBefore {
                    LabeledContent("Reminder schedule", value: daysBefore.map { "H-\($0)" }.joined(separator: ", "))
                        .listRowSeparator(.hidden)
                }
            } header: {
                Text("Details").foregroundStyle(Theme.textSecondary)
            }

            Section {
                CustomReminderSection(item: item)
                    .listRowInsets(EdgeInsets())
                    .listRowBackground(Color.clear)
            }
        }
        .scrollContentBackground(.hidden)
        .background(Theme.background)
        .navigationTitle(item.title)
        .navigationBarTitleDisplayMode(.inline)
        .tint(Theme.brand)
        .sheet(isPresented: $showingWalletPreview) {
            WalletPreviewView(item: item)
        }
    }

    private var headerCard: some View {
        VStack(spacing: 18) {
            UrgencyRing(daysRemaining: item.daysRemaining, urgency: item.urgency)
                .scaleEffect(1.8)
                .padding(.top, 8)

            StatusBadge(urgency: item.urgency)

            Text(item.isOverdue ? "This was due \(-item.daysRemaining) days ago" : "\(item.daysRemaining) days until due")
                .font(.subheadline)
                .foregroundStyle(Theme.textSecondary)
        }
        .padding(24)
        .frame(maxWidth: .infinity)
        .cardSurface()
        .padding(.horizontal, 4)
        .padding(.bottom, 8)
    }
}

#Preview {
    NavigationStack {
        ItemDetailView(item: SampleData.items[0])
    }
}
