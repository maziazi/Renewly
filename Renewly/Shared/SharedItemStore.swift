//
//  SharedItemStore.swift
//  Renewly
//
//  The bridge between the main app and the widget extension. Widgets run
//  in their own process with no access to the app's Keychain-backed
//  network session, so the app writes a lightweight snapshot here every
//  time it successfully loads items, and the widget only ever reads it.
//
//  Shared via an App Group container — this file is compiled into BOTH
//  targets (see project.yml).
//

import Foundation

struct WidgetItemSummary: Codable, Identifiable {
    let id: String
    let title: String
    let dueDate: Date
    let categoryIconSymbol: String

    var daysRemaining: Int {
        Calendar.current.dateComponents(
            [.day],
            from: Calendar.current.startOfDay(for: .now),
            to: Calendar.current.startOfDay(for: dueDate)
        ).day ?? 0
    }
}

enum SharedItemStore {
    /// Must match the App Group entitlement on both targets exactly.
    private static let appGroupId = "group.com.maziazi.Renewly"
    private static let key = "widget_item_summaries"

    private static var defaults: UserDefaults? {
        UserDefaults(suiteName: appGroupId)
    }

    static func save(_ items: [TrackableItem]) {
        let summaries = items
            .sorted { $0.dueDate < $1.dueDate }
            .prefix(10)
            .map {
                WidgetItemSummary(id: $0.id, title: $0.title, dueDate: $0.dueDate, categoryIconSymbol: $0.categoryIconSymbol)
            }
        guard let data = try? JSONEncoder().encode(Array(summaries)) else { return }
        defaults?.set(data, forKey: key)
    }

    static func load() -> [WidgetItemSummary] {
        guard let data = defaults?.data(forKey: key),
              let summaries = try? JSONDecoder().decode([WidgetItemSummary].self, from: data)
        else { return [] }
        return summaries
    }
}
