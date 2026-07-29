//
//  SampleData.swift
//  Renewly
//

import Foundation

/// Fixture data for `#Preview` blocks and `AppConfig.usesSampleData`.
/// Deliberately covers all three urgency tiers, one very long title, and
/// one item with no photo — a layout only checked against short, happy-path
/// content isn't finished.
enum SampleData {
    static let categories: [ItemCategory] = [
        ItemCategory(id: "cat-vehicle", name: "Kendaraan", iconSymbol: "car.fill", isSystem: true, daysBefore: [30, 7, 1]),
        ItemCategory(id: "cat-identity", name: "Identitas", iconSymbol: "person.text.rectangle.fill", isSystem: true, daysBefore: [60, 30, 7]),
        ItemCategory(id: "cat-warranty", name: "Garansi", iconSymbol: "shippingbox.fill", isSystem: true, daysBefore: [14, 3]),
        ItemCategory(id: "cat-subscription", name: "Langganan", iconSymbol: "arrow.triangle.2.circlepath", isSystem: true, daysBefore: [3])
    ]

    static let items: [TrackableItem] = [
        TrackableItem(
            id: "item-1",
            title: "STNK Honda Vario 125 — Plat B 1234 XYZ",
            dueDate: Calendar.current.date(byAdding: .day, value: -2, to: .now)!,
            photoURL: "sample-stnk",
            status: .active,
            categoryId: "cat-vehicle", categoryName: "Kendaraan", categoryIconSymbol: "car.fill",
            daysBefore: [30, 7, 1]
        ),
        TrackableItem(
            id: "item-2",
            title: "Paspor",
            dueDate: Calendar.current.date(byAdding: .day, value: 18, to: .now)!,
            photoURL: "sample-passport",
            status: .active,
            categoryId: "cat-identity", categoryName: "Identitas", categoryIconSymbol: "person.text.rectangle.fill",
            daysBefore: [60, 30, 7]
        ),
        TrackableItem(
            id: "item-3",
            title: "Garansi Smart TV LED 55 Inch",
            dueDate: Calendar.current.date(byAdding: .day, value: 45, to: .now)!,
            photoURL: nil,
            status: .active,
            categoryId: "cat-warranty", categoryName: "Garansi", categoryIconSymbol: "shippingbox.fill",
            daysBefore: [14, 3]
        ),
        TrackableItem(
            id: "item-4",
            title: "SIM C",
            dueDate: Calendar.current.date(byAdding: .day, value: 4, to: .now)!,
            photoURL: "sample-sim",
            status: .active,
            categoryId: "cat-identity", categoryName: "Identitas", categoryIconSymbol: "person.text.rectangle.fill",
            daysBefore: [60, 30, 7]
        )
    ]
}
