//
//  ItemCard.swift
//  Renewly
//
//  The hero element — deliberately pass-shaped (radius 20, the one
//  exception to the standard 16pt card radius) since this is the visual
//  metaphor the whole product is built around: a card that lives in your
//  Wallet as its deadline approaches.
//

import SwiftUI

struct ItemCard: View {
    let item: TrackableItem

    var body: some View {
        HStack(spacing: 14) {
            // No circle backing — the category color is always brand
            // regardless of category, so a soft-circle here would encode
            // nothing beyond decoration. The urgency edge stripe + ring
            // are the actual status indicators on this card.
            Image(systemName: item.categoryIconSymbol)
                .font(.title2)
                .foregroundStyle(Theme.brand)
                .frame(width: 28, alignment: .center)

            VStack(alignment: .leading, spacing: 4) {
                Text(item.title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Theme.textPrimary)
                    .lineLimit(2)

                Text(item.categoryName)
                    .font(.caption)
                    .foregroundStyle(Theme.textSecondary)

                dueDateLine
            }

            Spacer(minLength: 8)

            UrgencyRing(daysRemaining: item.daysRemaining, urgency: item.urgency)

            // Drawn here, inside the card, instead of relying on List's own
            // disclosure accessory — that one renders outside the card as
            // an orphaned chevron floating in the row's margin.
            Image(systemName: "chevron.right")
                .font(.caption.weight(.semibold))
                .foregroundStyle(Theme.textSecondary.opacity(0.6))
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardSurface(radius: Theme.Radius.pass)
        .overlay(alignment: .leading) {
            // A thin band of the urgency color along the leading edge —
            // the only place urgency color touches a large-ish surface,
            // and even then it's a 4pt sliver, not a fill.
            RoundedRectangle(cornerRadius: 2)
                .fill(item.urgency.color)
                .frame(width: 4)
                .padding(.vertical, 10)
                .padding(.leading, 4)
        }
    }

    private var dueDateLine: some View {
        Label {
            Text(item.dueDate, format: .dateTime.day().month(.abbreviated).year())
        } icon: {
            Image(systemName: "calendar")
        }
        .font(.caption2)
        .foregroundStyle(item.isOverdue ? Theme.urgent : Theme.textSecondary)
    }
}

#Preview {
    VStack(spacing: 12) {
        ForEach(SampleData.items) { ItemCard(item: $0) }
    }
    .padding()
    .background(Theme.background)
}
