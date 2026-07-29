//
//  StatusBadge.swift
//  Renewly
//

import SwiftUI

struct StatusBadge: View {
    let urgency: UrgencyLevel
    /// See `UrgencyRing.tint` — same reasoning, needed when this badge
    /// sits on the Wallet pass's `Theme.brand` fill instead of a neutral
    /// surface.
    var tint: Color?

    private var color: Color { tint ?? urgency.color }

    var body: some View {
        Label(urgency.label, systemImage: urgency.symbolName)
            .font(.caption.weight(.semibold))
            .labelStyle(.titleAndIcon)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(color.opacity(0.16), in: Capsule())
            .overlay(Capsule().strokeBorder(color.opacity(0.32), lineWidth: 1))
            .foregroundStyle(color)
    }
}

#Preview {
    VStack(alignment: .leading, spacing: 10) {
        StatusBadge(urgency: .urgent)
        StatusBadge(urgency: .soon)
        StatusBadge(urgency: .safe)
    }
    .padding()
}
