//
//  ScheduleViewModel.swift
//  Renewly
//

import Foundation
import Observation

@Observable
final class ScheduleViewModel {
    private(set) var categories: [ItemCategory] = []
    var isLoading = false
    var isSaving = false
    var errorMessage: String?

    func load() async {
        if AppConfig.usesSampleData {
            categories = SampleData.categories
            return
        }

        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            categories = try await NetworkService.shared.request("category-list", method: .get)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    /// Adds a user-defined category beyond the 4 seeded defaults —
    /// exercises `category-create`, which also seeds a default 30/7/1
    /// schedule row so the new category is immediately editable.
    func createCategory(name: String, iconSymbol: String) async {
        struct Body: Encodable {
            let name: String
            let iconSymbol: String
            enum CodingKeys: String, CodingKey { case name; case iconSymbol = "icon_symbol" }
        }

        isSaving = true
        errorMessage = nil
        defer { isSaving = false }

        if AppConfig.usesSampleData {
            let category = ItemCategory(
                id: "cat-\(UUID().uuidString.prefix(8))",
                name: name, iconSymbol: iconSymbol, isSystem: false, daysBefore: [30, 7, 1]
            )
            categories.append(category)
            Haptics.success()
            return
        }

        do {
            let category: ItemCategory = try await NetworkService.shared.request("category-create", body: Body(name: name, iconSymbol: iconSymbol))
            categories.append(category)
            Haptics.success()
        } catch {
            errorMessage = error.localizedDescription
            Haptics.error()
        }
    }

    /// This is the call that proves the "declarative rule" claim: a
    /// category's reminder thresholds are rewritten as data via
    /// `schedule-set`, with no code change or redeploy required.
    func updateSchedule(categoryId: String, daysBefore: [Int]) async {
        struct Body: Encodable {
            let categoryId: String
            let daysBefore: [Int]
            enum CodingKeys: String, CodingKey {
                case categoryId = "category_id"
                case daysBefore = "days_before"
            }
        }

        isSaving = true
        errorMessage = nil
        defer { isSaving = false }

        if AppConfig.usesSampleData {
            if let index = categories.firstIndex(where: { $0.id == categoryId }) {
                categories[index].daysBefore = daysBefore.sorted(by: >)
            }
            Haptics.success()
            return
        }

        do {
            let body = Body(categoryId: categoryId, daysBefore: daysBefore)
            let _: ItemCategory = try await NetworkService.shared.request("schedule-set", body: body)
            Haptics.success()
            await load()
        } catch {
            errorMessage = error.localizedDescription
            Haptics.error()
        }
    }
}
