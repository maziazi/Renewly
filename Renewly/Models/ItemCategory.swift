//
//  ItemCategory.swift
//  Renewly
//

import Foundation

struct ItemCategory: Codable, Identifiable, Hashable {
    let id: String
    let name: String
    let iconSymbol: String
    let isSystem: Bool
    /// Nil until a schedule row exists — `category-create` always seeds
    /// one, so this is only nil for data that predates that guarantee.
    var daysBefore: [Int]?

    enum CodingKeys: String, CodingKey {
        case id, name
        case iconSymbol = "icon_symbol"
        case isSystem = "is_system"
        case daysBefore = "days_before"
    }
}
