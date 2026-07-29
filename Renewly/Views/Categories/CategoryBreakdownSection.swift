//
//  CategoryBreakdownSection.swift
//  Renewly
//
//  The research view: for this category, exactly how many items currently
//  have a reminder riding on it, and which ones. Lives at the bottom of
//  the same editor sheet so the answer is right next to the rule that
//  produced it, instead of a separate screen someone has to go find.
//

import SwiftUI

struct CategoryBreakdownSection: View {
    let items: [TrackableItem]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Tracked in this category (\(items.count))")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Theme.textPrimary)

            if items.isEmpty {
                Text("No items are using this category's reminders yet.")
                    .font(.caption)
                    .foregroundStyle(Theme.textSecondary)
            } else {
                VStack(spacing: 6) {
                    ForEach(items) { item in
                        HStack(spacing: 10) {
                            RoundedRectangle(cornerRadius: 1.5)
                                .fill(item.urgency.color)
                                .frame(width: 3, height: 24)

                            VStack(alignment: .leading, spacing: 1) {
                                Text(item.title)
                                    .font(.footnote.weight(.medium))
                                    .foregroundStyle(Theme.textPrimary)
                                    .lineLimit(1)
                                Text(item.dueDate, format: .dateTime.day().month(.abbreviated).year())
                                    .font(.caption2)
                                    .foregroundStyle(Theme.textSecondary)
                            }

                            Spacer()

                            Text("\(item.daysRemaining)d")
                                .font(.caption2.weight(.semibold))
                                .foregroundStyle(item.urgency.color)
                        }
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(Theme.surface, in: RoundedRectangle(cornerRadius: 10))
                    }
                }
            }
        }
        .padding(16)
        .cardSurface()
    }
}

#Preview {
    CategoryBreakdownSection(items: SampleData.items)
        .padding()
        .background(Theme.background)
}
