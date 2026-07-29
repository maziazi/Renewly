//
//  TrackableItem.swift
//  Renewly
//

import Foundation

enum ItemStatus: String, Codable {
    case active, resolved, archived
}

struct TrackableItem: Codable, Identifiable, Hashable {
    let id: String
    var title: String
    var dueDate: Date
    let photoURL: String?
    var status: ItemStatus
    let categoryId: String
    let categoryName: String
    let categoryIconSymbol: String
    /// The category's declared reminder thresholds, denormalized in from
    /// `item-list`'s join — this is what `urgency` and the ring visualize.
    let daysBefore: [Int]?

    enum CodingKeys: String, CodingKey {
        case id, title, status
        case dueDate = "due_date"
        case photoURL = "photo_url"
        case categoryId = "category_id"
        case categoryName = "category_name"
        case categoryIconSymbol = "icon_symbol"
        case daysBefore = "days_before"
    }

    var daysRemaining: Int {
        Calendar.current.dateComponents([.day], from: Calendar.current.startOfDay(for: .now), to: Calendar.current.startOfDay(for: dueDate)).day ?? 0
    }

    var urgency: UrgencyLevel {
        UrgencyLevel(daysRemaining: daysRemaining)
    }

    var isOverdue: Bool { daysRemaining < 0 }
}
