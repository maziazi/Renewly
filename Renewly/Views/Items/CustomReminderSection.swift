//
//  CustomReminderSection.swift
//  Renewly
//
//  Lives inside ItemDetailView, below the category/due-date details. The
//  category's H-N chips (edited from Rules) set a shared *rule* applied to
//  every item in that category; this section sets a *personal one-off* for
//  THIS item specifically — "remind me about the passport this exact
//  evening" — independent of any category schedule. See
//  CustomReminderStore for why this is a local notification, not a Sub0
//  cron entry, and why it's scoped to an item rather than a category.
//

import SwiftUI

struct CustomReminderSection: View {
    let item: TrackableItem

    @State private var reminders: [CustomReminder] = []
    @State private var isAdding = false
    @State private var pickedDate = Date().addingTimeInterval(3600)
    @State private var note = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Your own reminder times")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Theme.textPrimary)
                Spacer()
                Button {
                    Haptics.selection()
                    withAnimation(Theme.springy) { isAdding.toggle() }
                } label: {
                    Image(systemName: isAdding ? "xmark.circle.fill" : "plus.circle.fill")
                        .foregroundStyle(Theme.brand)
                }
            }

            Text("Besides \(item.categoryName)'s shared schedule, set any specific date and time you personally want to be reminded about this item — Renewly notifies you locally, no due date required.")
                .font(.caption)
                .foregroundStyle(Theme.textSecondary)

            if isAdding {
                VStack(alignment: .leading, spacing: 10) {
                    DatePicker("Remind me at", selection: $pickedDate)
                        .datePickerStyle(.compact)
                    TextField("What should the reminder say? (optional)", text: $note)
                        .textFieldStyle(.roundedBorder)
                    Button("Save Reminder") {
                        Haptics.impact()
                        CustomReminderStore.add(itemId: item.id, itemTitle: item.title, fireDate: pickedDate, note: note)
                        reminders = CustomReminderStore.reminders(for: item.id)
                        note = ""
                        withAnimation(Theme.springy) { isAdding = false }
                    }
                    .buttonStyle(.borderedProminent)
                    .foregroundStyle(Theme.textOnBrand)
                    .controlSize(.small)
                }
                .padding(12)
                .background(Theme.surface, in: RoundedRectangle(cornerRadius: 12))
            }

            if reminders.isEmpty {
                Text("No custom reminders yet for this item.")
                    .font(.caption2)
                    .foregroundStyle(Theme.textSecondary)
            } else {
                VStack(spacing: 6) {
                    ForEach(reminders) { reminder in
                        HStack {
                            VStack(alignment: .leading, spacing: 1) {
                                Text(reminder.fireDate, format: .dateTime.day().month(.abbreviated).hour().minute())
                                    .font(.footnote.weight(.medium))
                                    .foregroundStyle(Theme.textPrimary)
                                if !reminder.note.isEmpty {
                                    Text(reminder.note)
                                        .font(.caption2)
                                        .foregroundStyle(Theme.textSecondary)
                                        .lineLimit(1)
                                }
                            }
                            Spacer()
                            Button {
                                Haptics.impact()
                                CustomReminderStore.remove(reminder)
                                reminders = CustomReminderStore.reminders(for: item.id)
                            } label: {
                                Image(systemName: "trash")
                                    .foregroundStyle(Theme.urgent)
                            }
                            .frame(width: 44, height: 44)
                        }
                        .padding(.horizontal, 10)
                        .background(Theme.surface, in: RoundedRectangle(cornerRadius: 10))
                    }
                }
            }
        }
        .padding(16)
        .cardSurface()
        .onAppear { reminders = CustomReminderStore.reminders(for: item.id) }
    }
}

#Preview {
    CustomReminderSection(item: SampleData.items[0])
        .padding()
        .background(Theme.background)
}
