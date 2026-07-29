//
//  RenewlyShortcuts.swift
//  Renewly
//
//  Registers `DueItemsIntent` as a system Siri Shortcut so "Hey Siri, what's
//  due in Renewly" works out of the box — no user setup in the Shortcuts
//  app required.
//

import AppIntents

struct RenewlyShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: DueItemsIntent(),
            phrases: [
                "What's due in \(.applicationName)",
                "Check \(.applicationName) deadlines",
                "What's coming up in \(.applicationName)"
            ],
            shortTitle: "Check What's Due",
            systemImageName: "clock.badge.checkmark.fill"
        )
    }
}
