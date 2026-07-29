//
//  RenewlyWidget.swift
//  RenewlyWidget
//
//  FR-E2 (SRS §3, Module E): "Widget home screen menampilkan jumlah item
//  yang jatuh tempo dalam 30 hari ke depan." Reads the snapshot
//  `ItemListViewModel.load()` writes via `SharedItemStore` — the widget
//  process never talks to Sub0 directly.
//

import WidgetKit
import SwiftUI

struct RenewlyEntry: TimelineEntry {
    let date: Date
    let items: [WidgetItemSummary]

    var dueWithin30Days: Int {
        items.filter { $0.daysRemaining <= 30 }.count
    }

    var mostUrgent: WidgetItemSummary? {
        items.min { $0.daysRemaining < $1.daysRemaining }
    }
}

struct RenewlyTimelineProvider: TimelineProvider {
    func placeholder(in context: Context) -> RenewlyEntry {
        RenewlyEntry(date: .now, items: WidgetSampleData.items)
    }

    func getSnapshot(in context: Context, completion: @escaping (RenewlyEntry) -> Void) {
        let items = context.isPreview ? WidgetSampleData.items : SharedItemStore.load()
        completion(RenewlyEntry(date: .now, items: items))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<RenewlyEntry>) -> Void) {
        let entry = RenewlyEntry(date: .now, items: SharedItemStore.load())
        // The backend cron re-evaluates daily at 07:00 (see
        // backend/abi/cron-reminder-check.json) — refreshing the widget
        // hourly is enough to stay in sync without polling Sub0 directly.
        let nextRefresh = Calendar.current.date(byAdding: .hour, value: 1, to: .now) ?? .now
        completion(Timeline(entries: [entry], policy: .after(nextRefresh)))
    }
}

struct RenewlyWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: RenewlyEntry

    var body: some View {
        switch family {
        case .systemSmall: smallView
        default: mediumView
        }
    }

    private var smallView: some View {
        VStack(alignment: .leading, spacing: 6) {
            Image(systemName: "clock.badge.checkmark.fill")
                .font(.title3)
                .foregroundStyle(Theme.brand)
            Spacer()
            Text("\(entry.dueWithin30Days)")
                .font(.system(size: 34, weight: .bold, design: .rounded))
                .foregroundStyle(Theme.textPrimary)
                .monospacedDigit()
            Text("due within 30 days")
                .font(.caption2)
                .foregroundStyle(Theme.textSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .containerBackground(Theme.background, for: .widget)
    }

    private var mediumView: some View {
        HStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 4) {
                Text("\(entry.dueWithin30Days)")
                    .font(.system(size: 34, weight: .bold, design: .rounded))
                    .foregroundStyle(Theme.textPrimary)
                    .monospacedDigit()
                Text("due within 30 days")
                    .font(.caption)
                    .foregroundStyle(Theme.textSecondary)
            }
            .frame(width: 110, alignment: .leading)

            Divider()

            if let next = entry.mostUrgent {
                VStack(alignment: .leading, spacing: 4) {
                    Text("NEXT UP")
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(Theme.textSecondary)
                    Text(next.title)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Theme.textPrimary)
                        .lineLimit(2)
                    Text(next.daysRemaining < 0 ? "\(-next.daysRemaining) days overdue" : "\(next.daysRemaining) days left")
                        .font(.caption)
                        .foregroundStyle(UrgencyLevel(daysRemaining: next.daysRemaining).color)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            } else {
                Text("Nothing tracked yet")
                    .font(.subheadline)
                    .foregroundStyle(Theme.textSecondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .padding()
        .containerBackground(Theme.background, for: .widget)
    }
}

struct RenewlyWidget: Widget {
    let kind = "RenewlyWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: RenewlyTimelineProvider()) { entry in
            RenewlyWidgetView(entry: entry)
        }
        .configurationDisplayName("Renewly")
        .description("See how many deadlines are coming up.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

/// Preview-only fixture — kept inside the widget target so the extension
/// has no compile-time dependency on the app target's `SampleData`.
enum WidgetSampleData {
    static let items: [WidgetItemSummary] = [
        WidgetItemSummary(id: "1", title: "STNK Honda Vario 125", dueDate: Calendar.current.date(byAdding: .day, value: -2, to: .now)!, categoryIconSymbol: "car.fill"),
        WidgetItemSummary(id: "2", title: "Paspor", dueDate: Calendar.current.date(byAdding: .day, value: 18, to: .now)!, categoryIconSymbol: "person.text.rectangle.fill")
    ]
}

#Preview(as: .systemSmall) {
    RenewlyWidget()
} timeline: {
    RenewlyEntry(date: .now, items: WidgetSampleData.items)
}

#Preview(as: .systemMedium) {
    RenewlyWidget()
} timeline: {
    RenewlyEntry(date: .now, items: WidgetSampleData.items)
}
