//
//  CategoryTile.swift
//  Renewly
//
//  Replaces the old inline List row. Each category becomes a square tile —
//  its own icon is the only color cue (never the urgency palette, which
//  belongs to Items only), so the grid reads like a gallery of stamped
//  document types, not a settings form.
//

import SwiftUI

struct CategoryTile: View {
    let category: ItemCategory
    var trackedCount: Int = 0

    private var scheduleSummary: String {
        guard let days = category.daysBefore, !days.isEmpty else { return "No reminders set" }
        return days.sorted(by: >).map { "H-\($0)" }.joined(separator: " · ")
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Image(systemName: category.iconSymbol)
                    .font(.title2)
                    .foregroundStyle(Theme.brand)
                Spacer()
                if trackedCount > 0 {
                    Text("\(trackedCount)")
                        .font(.caption2.weight(.bold))
                        .foregroundStyle(Theme.textOnBrand)
                        .frame(minWidth: 18, minHeight: 18)
                        .background(Theme.brand, in: Circle())
                }
            }

            Spacer(minLength: 0)

            Text(category.name)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Theme.textPrimary)
                .lineLimit(1)

            Text(scheduleSummary)
                .font(.caption2)
                .foregroundStyle(Theme.textSecondary)
                .lineLimit(1)
        }
        .padding(14)
        .frame(height: 108, alignment: .topLeading)
        .frame(maxWidth: .infinity)
        .cardSurface()
    }
}

#Preview {
    LazyVGrid(columns: [GridItem(.adaptive(minimum: 150), spacing: 12)], spacing: 12) {
        ForEach(SampleData.categories) { CategoryTile(category: $0) }
    }
    .padding()
    .background(Theme.background)
}
