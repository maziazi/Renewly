//
//  Haptics.swift
//  Renewly
//

#if os(iOS)
import UIKit
#endif

/// A caught deadline should feel different from a missed one. Wrapped here
/// so call sites stay one line.
enum Haptics {
    static func success() {
        #if os(iOS)
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        #endif
    }

    /// An item just entered the urgent (< 7 day) zone.
    static func warning() {
        #if os(iOS)
        UINotificationFeedbackGenerator().notificationOccurred(.warning)
        #endif
    }

    static func error() {
        #if os(iOS)
        UINotificationFeedbackGenerator().notificationOccurred(.error)
        #endif
    }

    /// Committing an action before its result is known (saving a scanned item).
    static func impact() {
        #if os(iOS)
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        #endif
    }

    /// Opening a tile/row into detail — a lighter cue than `impact()`,
    /// nothing is being committed yet.
    static func selection() {
        #if os(iOS)
        UISelectionFeedbackGenerator().selectionChanged()
        #endif
    }
}
