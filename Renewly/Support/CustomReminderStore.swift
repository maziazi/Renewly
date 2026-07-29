//
//  CustomReminderStore.swift
//  Renewly
//
//  A personal reminder time the user sets themselves, on top of whatever
//  the item's category schedule (H-30/H-7/H-1) already covers. Sub0's cron
//  only understands day-before thresholds relative to an item's due date
//  (see backend/abi/cron-reminder-check.json) — an arbitrary one-off date
//  picked freely by the user has no equivalent on that side, so this is
//  deliberately local-only: stored in UserDefaults, delivered via
//  UNUserNotificationCenter, never synced to Sub0.
//
//  Scoped to a specific item (not a category): a category can hold
//  several items ("Identitas" has both a passport and a driver's license),
//  and a reminder set from a category-level screen has no way to say
//  which one it's actually about. Scoping to itemId means the notification
//  can name the exact document, and two items in the same category can
//  have entirely different personal reminder times.
//

import Foundation
import UserNotifications

struct CustomReminder: Codable, Identifiable, Hashable {
    let id: String
    let itemId: String
    var fireDate: Date
    var note: String

    init(itemId: String, fireDate: Date, note: String) {
        self.id = UUID().uuidString
        self.itemId = itemId
        self.fireDate = fireDate
        self.note = note
    }
}

enum CustomReminderStore {
    private static let key = "custom_reminders"

    private static var all: [CustomReminder] {
        get {
            guard let data = UserDefaults.standard.data(forKey: key),
                  let reminders = try? JSONDecoder().decode([CustomReminder].self, from: data)
            else { return [] }
            return reminders
        }
        set {
            guard let data = try? JSONEncoder().encode(newValue) else { return }
            UserDefaults.standard.set(data, forKey: key)
        }
    }

    static func reminders(for itemId: String) -> [CustomReminder] {
        all.filter { $0.itemId == itemId }.sorted { $0.fireDate < $1.fireDate }
    }

    @discardableResult
    static func add(itemId: String, itemTitle: String, fireDate: Date, note: String) -> CustomReminder {
        let reminder = CustomReminder(itemId: itemId, fireDate: fireDate, note: note)
        all.append(reminder)
        scheduleNotification(for: reminder, itemTitle: itemTitle)
        return reminder
    }

    static func remove(_ reminder: CustomReminder) {
        all.removeAll { $0.id == reminder.id }
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [reminder.id])
    }

    private static func scheduleNotification(for reminder: CustomReminder, itemTitle: String) {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { granted, _ in
            guard granted else { return }

            let content = UNMutableNotificationContent()
            content.title = itemTitle
            content.body = reminder.note.isEmpty ? "Your reminder for this item." : reminder.note
            content.sound = .default

            let comps = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: reminder.fireDate)
            let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: false)
            let request = UNNotificationRequest(identifier: reminder.id, content: content, trigger: trigger)
            UNUserNotificationCenter.current().add(request)
        }
    }
}
