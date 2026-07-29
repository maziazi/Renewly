//
//  ItemRowCompact.swift
//  Renewly
//
//  The dense counterpart to `ItemCard`. Low-urgency groups can contain many
//  items that don't each need full attention — this trades the hero ring
//  for a small trailing badge and cuts padding to the minimum that still
//  clears a 44pt touch target, so a long "On Track" list stays scannable
//  instead of scrolling forever.
//

import SwiftUI

struct ItemRowCompact: View {
    let item: TrackableItem

    var body: some View {
        HStack(spacing: 10) {
            RoundedRectangle(cornerRadius: 1.5)
                .fill(item.urgency.color)
                .frame(width: 3, height: 28)

            Image(systemName: item.categoryIconSymbol)
                .font(.subheadline)
                .foregroundStyle(Theme.brand)
                .frame(width: 20)

            VStack(alignment: .leading, spacing: 1) {
                Text(item.title)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(Theme.textPrimary)
                    .lineLimit(1)
                Text(item.dueDate, format: .dateTime.day().month(.abbreviated).year())
                    .font(.caption2)
                    .foregroundStyle(Theme.textSecondary)
            }

            Spacer(minLength: 8)

            Text("\(item.daysRemaining)d")
                .font(.caption.weight(.semibold))
                .foregroundStyle(item.urgency.color)

            // Drawn here instead of relying on List's own disclosure
            // accessory, which renders as a chevron floating outside the
            // row's own background — see ItemCard for the same fix.
            Image(systemName: "chevron.right")
                .font(.caption2.weight(.semibold))
                .foregroundStyle(Theme.textSecondary.opacity(0.5))
        }
        .padding(.vertical, 8)
        .padding(.horizontal, 12)
        .frame(minHeight: 44)
        .background(Theme.surface, in: RoundedRectangle(cornerRadius: 10))
    }
}

#Preview {
    VStack(spacing: 4) {
        ForEach(SampleData.items) { ItemRowCompact(item: $0) }
    }
    .padding()
    .background(Theme.background)
}
