//
//  ItemListViewModelTests.swift
//  RenewlyTests
//

import Testing
import Foundation
@testable import Renewy

@MainActor
struct ItemListViewModelTests {

    @Test("Sample data loads and groups into the three urgency tiers, ordered urgent-first")
    func loadsAndGroupsSampleData() async {
        let viewModel = ItemListViewModel()
        await viewModel.load()

        #expect(!viewModel.items.isEmpty)

        let levels = viewModel.itemsByUrgency.map(\.level.label)
        // Whichever tiers are present must appear in urgent → soon → safe
        // order — a donor-facing app can't have "On Track" listed above
        // "Urgent", even if the underlying dictionary iterates unordered.
        let expectedOrder = ["Urgent", "Soon", "On Track"]
        let filteredExpected = expectedOrder.filter { levels.contains($0) }
        #expect(levels == filteredExpected)
    }

    @Test("Every item in the loaded set is grouped exactly once")
    func everyItemAppearsExactlyOnce() async {
        let viewModel = ItemListViewModel()
        await viewModel.load()

        let groupedCount = viewModel.itemsByUrgency.reduce(0) { $0 + $1.items.count }
        #expect(groupedCount == viewModel.items.count)
    }

    @Test("Within each urgency group, items are sorted by due date ascending")
    func groupsAreSortedByDueDate() async {
        let viewModel = ItemListViewModel()
        await viewModel.load()

        for group in viewModel.itemsByUrgency {
            let dates = group.items.map(\.dueDate)
            #expect(dates == dates.sorted())
        }
    }
}
