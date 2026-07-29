//
//  ItemListViewModel.swift
//  Renewly
//

import Foundation
import Observation

@Observable
final class ItemListViewModel {
    private(set) var items: [TrackableItem] = []
    private(set) var categories: [ItemCategory] = []
    var isLoading = false
    var errorMessage: String?

    var itemsByUrgency: [(level: UrgencyLevel, items: [TrackableItem])] {
        let grouped = Dictionary(grouping: items) { $0.urgency }
        let order: [UrgencyLevel] = [.urgent, .soon, .safe]
        return order.compactMap { level in
            guard let group = grouped[level], !group.isEmpty else { return nil }
            return (level, group.sorted { $0.dueDate < $1.dueDate })
        }
    }

    func load() async {
        if AppConfig.usesSampleData {
            items = SampleData.items
            categories = SampleData.categories
            SharedItemStore.save(items)
            WidgetReloader.reloadAll()
            return
        }

        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            async let itemsTask: [TrackableItem] = NetworkService.shared.request("item-list", method: .get)
            async let categoriesTask: [ItemCategory] = NetworkService.shared.request("category-list", method: .get)
            (items, categories) = try await (itemsTask, categoriesTask)
            SharedItemStore.save(items)
            WidgetReloader.reloadAll()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func markResolved(_ item: TrackableItem) async {
        struct Body: Encodable {
            let itemId: String
            let status: String
            enum CodingKeys: String, CodingKey { case itemId = "item_id"; case status }
        }

        if AppConfig.usesSampleData {
            items.removeAll { $0.id == item.id }
            Haptics.success()
            return
        }

        do {
            let _: TrackableItem = try await NetworkService.shared.request(
                "item-update", body: Body(itemId: item.id, status: "resolved")
            )
            Haptics.success()
            await load()
        } catch {
            errorMessage = error.localizedDescription
            Haptics.error()
        }
    }
}
