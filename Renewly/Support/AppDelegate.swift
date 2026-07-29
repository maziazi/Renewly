//
//  AppDelegate.swift
//  Renewly
//
//  UIKit lifecycle hooks that SwiftUI's App protocol doesn't expose
//  directly — remote notification registration needs these two callbacks.
//

import UIKit
import UserNotifications

final class AppDelegate: NSObject, UIApplicationDelegate {
    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil
    ) -> Bool {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, _ in
            guard granted else { return }
            DispatchQueue.main.async {
                application.registerForRemoteNotifications()
            }
        }
        return true
    }

    func application(
        _ application: UIApplication,
        didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data
    ) {
        PushNotificationService.didReceiveDeviceToken(deviceToken)
    }

    func application(
        _ application: UIApplication,
        didFailToRegisterForRemoteNotificationsWithError error: Error
    ) {
        // Expected in Simulator, or on a device before provisioning is
        // fully set up — reminders just stay Discord/local-only until
        // this resolves on a real device with a valid profile.
        print("[push] failed to register for remote notifications: \(error)")
    }
}
