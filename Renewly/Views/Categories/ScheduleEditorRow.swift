//
//  ScheduleEditorRow.swift
//  Renewly
//
//  A small visual rule-builder: tap chips to compose a category's reminder
//  schedule as data (mirrors the official n8n/Activepieces-style bonus
//  criterion, scoped to what fits in the time available), rather than a
//  single hardcoded threshold shipped in the app binary.
//

import SwiftUI

struct ScheduleEditorRow: View {
    let category: ItemCategory
    let onSave: (String, [Int]) -> Void

    @State private var selectedDays: Set<Int> = []
    private static let availableDays = [1, 3, 7, 14, 30, 60]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label(category.name, systemImage: category.iconSymbol)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Theme.textPrimary)

            FlowChips(days: Self.availableDays, selected: $selectedDays)

            if selectedDays != Set(category.daysBefore ?? []) {
                Button("Save Schedule") {
                    Haptics.impact()
                    onSave(category.id, selectedDays.sorted(by: >))
                }
                .buttonStyle(.bordered)
                .tint(Theme.brand)
                .controlSize(.small)
            }
        }
        .padding(16)
        .cardSurface()
        .onAppear { selectedDays = Set(category.daysBefore ?? []) }
    }
}

/// Tappable "H-N" chips — the visual-builder surface for `days_before`.
///
/// Each chip is a real `Button` (not `.onTapGesture` on a `Text`) so it
/// gets a proper 44×44pt hit target and native accessibility — the
/// capsule stays visually compact, but the tappable frame is taller.
private struct FlowChips: View {
    let days: [Int]
    @Binding var selected: Set<Int>

    private let columns = [GridItem(.adaptive(minimum: 64), spacing: 8)]

    var body: some View {
        LazyVGrid(columns: columns, alignment: .leading, spacing: 8) {
            ForEach(days, id: \.self) { day in
                let isOn = selected.contains(day)
                Button {
                    Haptics.impact()
                    if isOn { selected.remove(day) } else { selected.insert(day) }
                } label: {
                    Text("H-\(day)")
                        .font(.footnote.weight(.medium))
                        .padding(.horizontal, 12)
                        .frame(minWidth: 44, minHeight: 44)
                        .background(isOn ? Theme.brand : Theme.brand.opacity(0.08), in: Capsule())
                        .foregroundStyle(isOn ? Theme.textOnBrand : Theme.brand)
                }
                .buttonStyle(.plain)
            }
        }
    }
}

#Preview {
    ScheduleEditorRow(category: SampleData.categories[0], onSave: { _, _ in })
        .padding()
        .background(Theme.background)
}
