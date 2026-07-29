//
//  UrgencyLevel.swift
//  Renewly
//

import SwiftUI

/// Derived purely from `daysRemaining` — never stored, always computed, so
/// it's automatically correct every time the app is opened regardless of
/// when the item was created.
enum UrgencyLevel {
    case urgent   // < 7 days (or already overdue)
    case soon     // 7–30 days
    case safe     // > 30 days

    init(daysRemaining: Int) {
        switch daysRemaining {
        case ..<7: self = .urgent
        case 7..<30: self = .soon
        default: self = .safe
        }
    }

    var color: Color {
        switch self {
        case .urgent: Theme.urgent
        case .soon: Theme.soon
        case .safe: Theme.safe
        }
    }

    var symbolName: String {
        switch self {
        case .urgent: "exclamationmark.circle.fill"
        case .soon: "clock.fill"
        case .safe: "checkmark.circle.fill"
        }
    }

    var label: String {
        switch self {
        case .urgent: "Urgent"
        case .soon: "Soon"
        case .safe: "On Track"
        }
    }

    /// Continuous ring fill (not tied to the 3 discrete tiers above) — full
    /// at 0 days remaining, empty at 30+, clamped so overdue items still
    /// read as completely full rather than overflowing visually.
    static func ringProgress(daysRemaining: Int) -> Double {
        let clamped = min(max(daysRemaining, 0), 30)
        return 1.0 - (Double(clamped) / 30.0)
    }
}
