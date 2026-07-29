//
//  AppConfig.swift
//  Renewly
//

import Foundation

enum AppConfig {
    /// Mirrors Garntd's approach: sign-in stays fully implemented but
    /// gated off while the app is demoed screen-by-screen without a
    /// deployed backend. Flip to `true` once Sub0 is live.
    static let isAuthenticationEnabled = false

    /// While Sub0 isn't deployed, view models fall back to `SampleData`
    /// instead of surfacing a network error.
    static let usesSampleData = true
}
