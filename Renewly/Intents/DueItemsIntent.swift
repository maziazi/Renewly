//
//  DueItemsIntent.swift
//  Renewly
//
//  SRS FR-E2 / US-06: "Hey Siri, apa yang jatuh tempo?" — query-only,
//  read-only intent. Reuses the same `AppConfig.usesSampleData` fallback
//  as the rest of the app, since Sub0 isn't deployed yet.
//

import AppIntents

struct DueItemsIntent: AppIntent {
    static var title: LocalizedStringResource = "Check What's Due"
    static var description = IntentDescription(
        "Ask Renewly what's coming up before it's overdue.",
        categoryName: "Deadlines"
    )
    static var openAppWhenRun = false

    @Parameter(title: "Within days", default: 30)
    var withinDays: Int

    func perform() async throws -> some IntentResult & ProvidesDialog & ReturnsValue<[DueItemEntity]> {
        let items = AppConfig.usesSampleData ? SampleData.items : (try? await fetchLiveItems()) ?? []
        let due = items
            .filter { $0.daysRemaining <= withinDays }
            .sorted { $0.dueDate < $1.dueDate }

        let entities = due.map {
            DueItemEntity(id: $0.id, title: $0.title, daysRemaining: $0.daysRemaining, categoryName: $0.categoryName)
        }

        let dialog = Self.dialog(for: due)
        return .result(value: entities, dialog: dialog)
    }

    private func fetchLiveItems() async throws -> [TrackableItem] {
        try await NetworkService.shared.request("item-list", method: .get)
    }

    private static func dialog(for items: [TrackableItem]) -> IntentDialog {
        guard !items.isEmpty else {
            return IntentDialog("Nothing's coming up — you're all caught up.")
        }
        guard let first = items.first else {
            return IntentDialog("Nothing's coming up — you're all caught up.")
        }
        let remainder = items.count - 1
        let firstLine = first.isOverdue
            ? "\(first.title) is \(-first.daysRemaining) days overdue"
            : "\(first.title) is due in \(first.daysRemaining) days"

        if remainder == 0 {
            return IntentDialog("\(firstLine).")
        }
        return IntentDialog("\(firstLine), plus \(remainder) more coming up.")
    }
}

/// A lightweight, Siri-safe projection of `TrackableItem` — App Intents
/// entities need to be simple value types, not the full model with its
/// backend-shaped `CodingKeys`.
struct DueItemEntity: AppEntity {
    let id: String
    let title: String
    let daysRemaining: Int
    let categoryName: String

    static var typeDisplayRepresentation: TypeDisplayRepresentation = "Tracked Item"
    static var defaultQuery = DueItemEntityQuery()

    var displayRepresentation: DisplayRepresentation {
        DisplayRepresentation(
            title: "\(title)",
            subtitle: "\(categoryName) · \(daysRemaining) days"
        )
    }
}

struct DueItemEntityQuery: EntityQuery {
    func entities(for identifiers: [String]) async throws -> [DueItemEntity] {
        let items = AppConfig.usesSampleData ? SampleData.items : []
        return items
            .filter { identifiers.contains($0.id) }
            .map { DueItemEntity(id: $0.id, title: $0.title, daysRemaining: $0.daysRemaining, categoryName: $0.categoryName) }
    }
}
