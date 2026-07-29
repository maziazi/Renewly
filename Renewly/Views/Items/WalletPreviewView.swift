//
//  WalletPreviewView.swift
//  Renewly
//
//  Honest fallback for real `.pkpass` signing (which needs a distribution
//  certificate outside this build's reach — see PassKitService and the
//  Execution Plan §8 note). This renders the same visual the signed pass
//  would use, full-screen, so the Wallet metaphor is still demoable.
//

import SwiftUI

struct WalletPreviewView: View {
    let item: TrackableItem
    @Environment(\.dismiss) private var dismiss
    @State private var appeared = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                passCard
                    .scaleEffect(appeared ? 1 : 0.92)
                    .opacity(appeared ? 1 : 0)

                if !PassKitService.canAddPasses {
                    Label("Wallet isn't available in Simulator — on a real device this becomes an actual pass.", systemImage: "info.circle")
                        .font(.footnote)
                        .foregroundStyle(Theme.textSecondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 32)
                }

                Spacer()
            }
            .padding(.top, 32)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Theme.background)
            .navigationTitle("Wallet Preview")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
            }
        }
        .tint(Theme.brand)
        .onAppear {
            withAnimation(Theme.springy) { appeared = true }
        }
    }

    private var passCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Image(systemName: item.categoryIconSymbol)
                    .font(.title2)
                Spacer()
                StatusBadge(urgency: item.urgency, tint: Theme.textOnBrand)
            }

            Text(item.title)
                .font(.headline)
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)

            Spacer(minLength: 4)

            HStack(alignment: .bottom) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("DUE DATE")
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(Theme.textOnBrand.opacity(0.7))
                    Text(item.dueDate, format: .dateTime.day().month(.abbreviated).year())
                        .font(.headline)
                }
                Spacer()
                UrgencyRing(daysRemaining: item.daysRemaining, urgency: item.urgency, tint: Theme.textOnBrand)
            }
        }
        // `Theme.brand` (the card's own fill) flips from dark navy to
        // light blue in dark mode — a fixed `.white` label read fine on
        // the light-mode navy but fails contrast once the fill itself
        // turns light, so the label uses the same flipping token.
        .foregroundStyle(Theme.textOnBrand)
        .padding(22)
        .frame(width: 320, height: 220)
        .background(
            LinearGradient(
                colors: [Theme.brand, Theme.brand.opacity(0.85)],
                startPoint: .topLeading, endPoint: .bottomTrailing
            ),
            in: RoundedRectangle(cornerRadius: Theme.Radius.pass)
        )
        .shadow(color: Theme.brand.opacity(0.35), radius: 20, y: 12)
    }
}

#Preview {
    WalletPreviewView(item: SampleData.items[0])
}
