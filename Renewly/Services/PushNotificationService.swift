//
//  PushNotificationService.swift
//  Renewly
//

import Foundation

/// Bridges the raw APNs device token (available only from AppDelegate,
/// which fires independently of login state) to the `device-token-register`
/// Sub0 endpoint (which requires an authenticated user). The token may
/// arrive before or after sign-in, so it's cached here and sent whenever
/// both are available.
enum PushNotificationService {
    private static var pendingToken: String?

    static func didReceiveDeviceToken(_ tokenData: Data) {
        pendingToken = hexString(from: tokenData)
        Task { await registerIfPossible() }
    }

    /// Pulled out of `didReceiveDeviceToken` so tests can verify the
    /// encoding (APNs device tokens must be sent as lowercase hex, not the
    /// raw `Data` or a base64 string) without touching Keychain/network.
    static func hexString(from tokenData: Data) -> String {
        tokenData.map { String(format: "%02x", $0) }.joined()
    }

    /// Call again after sign-in/sign-up succeeds, in case the token arrived
    /// first (the common case — APNs registration happens at launch).
    static func registerIfPossible() async {
        guard let token = pendingToken, KeychainService.loadToken() != nil else { return }
        struct Body: Encodable { let device_token: String }
        struct Response: Decodable { let user_id: String; let apns_token: String }
        do {
            let _: Response = try await NetworkService.shared.request(
                "device-token-register", body: Body(device_token: token)
            )
        } catch {
            // Best-effort — next launch or next login retries automatically.
        }
    }
}
