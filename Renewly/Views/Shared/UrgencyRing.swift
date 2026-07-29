//
//  UrgencyRing.swift
//  Renewly
//
//  Renewly's signature visual element: a ring that fills as a deadline
//  approaches, so urgency reads at a glance without parsing a date string.
//

import SwiftUI

struct UrgencyRing: View {
    let daysRemaining: Int
    let urgency: UrgencyLevel
    /// Overrides the ring/label color. Needed on the Wallet pass, where
    /// the card's own fill is `Theme.brand` (which flips light in dark
    /// mode) — the semantic urgency hue reads fine on a neutral surface
    /// but loses contrast against that colored fill, so that call site
    /// passes `Theme.textOnBrand` instead of leaving this nil.
    var tint: Color?

    private var progress: Double {
        UrgencyLevel.ringProgress(daysRemaining: daysRemaining)
    }

    private var ringColor: Color { tint ?? urgency.color }

    var body: some View {
        ZStack {
            Circle()
                .stroke(ringColor.opacity(0.2), lineWidth: 5)

            Circle()
                .trim(from: 0, to: progress)
                .stroke(ringColor, style: StrokeStyle(lineWidth: 5, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(Theme.springy, value: progress)

            VStack(spacing: 0) {
                Text(daysRemaining < 0 ? "\(-daysRemaining)" : "\(daysRemaining)")
                    .font(.headline.weight(.bold))
                    .foregroundStyle(ringColor)
                    .monospacedDigit()
                    .minimumScaleFactor(0.6)
                Text(daysRemaining < 0 ? "late" : "days")
                    .font(.system(size: 9))
                    .foregroundStyle(tint?.opacity(0.75) ?? Theme.textSecondary)
            }
        }
        .frame(width: 46, height: 46)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(
            daysRemaining < 0
                ? "\(-daysRemaining) days overdue"
                : "\(daysRemaining) days remaining"
        )
    }
}

#Preview {
    HStack(spacing: 20) {
        UrgencyRing(daysRemaining: -2, urgency: .urgent)
        UrgencyRing(daysRemaining: 18, urgency: .soon)
        UrgencyRing(daysRemaining: 45, urgency: .safe)
    }
    .padding()
    .background(Theme.background)
}
