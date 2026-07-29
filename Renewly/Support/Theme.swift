//
//  Theme.swift
//  Renewly
//

import SwiftUI

/// Renewly's visual vocabulary.
///
/// Direction: **warm / tactile, document-like** — a physical paper trail of
/// stamped documents (STNK, paspor, kartu garansi), not a cold utility
/// dashboard. `brand` reads as an official seal ink; the urgency tiers read
/// as different stamp-ink colors, not a literal traffic light.
enum Theme {

    // MARK: - Palette

    /// Seal-ink blue. Dominant color — nav tint, primary buttons, empty-state icons.
    static let brand = Color.accentColor

    /// The three urgency tiers, styled as stamp-ink colors. These appear in
    /// small doses only — a ring, a badge, a date string — never as a large
    /// background fill.
    static let urgent = Color("StatusUrgent")   // < 7 days — brick stamp red
    static let soon = Color("StatusSoon")       // 7–30 days — sepia stamp amber
    static let safe = Color("StatusSafe")       // > 30 days — forest stamp green

    static let background = Color("BackgroundPaper")
    static let surface = Color("SurfaceCard")
    static let surfaceBorder = Color("SurfaceBorder")
    static let textPrimary = Color("TextPrimary")
    static let textSecondary = Color("TextSecondary")

    /// Label color for text sitting on a solid `brand`-filled surface.
    /// `brand` flips from dark navy (light mode) to light blue (dark
    /// mode) — a fixed `.white` label would fail contrast once the fill
    /// itself turns light, so this token flips the other way instead.
    static let textOnBrand = Color("TextOnBrand")

    // MARK: - Shape

    enum Radius {
        /// Standard card radius, used everywhere except the hero pass card.
        static let card: CGFloat = 16
        /// Reserved for the one element deliberately shaped like a Wallet
        /// pass — the exception, not a second standard.
        static let pass: CGFloat = 20
    }

    // MARK: - Motion

    static let springy: Animation = .bouncy(duration: 0.5)
}

extension View {
    /// Card surface with a hairline edge — content-layer weight, never glass.
    func cardSurface(radius: CGFloat = Theme.Radius.card) -> some View {
        background(Theme.surface, in: RoundedRectangle(cornerRadius: radius))
            .overlay(
                RoundedRectangle(cornerRadius: radius)
                    .strokeBorder(Theme.surfaceBorder, lineWidth: 1)
            )
    }
}
