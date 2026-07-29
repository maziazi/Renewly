//
//  PushNotificationServiceTests.swift
//  RenewlyTests
//
//  Covers hexString(from:) — the one pure, side-effect-free piece of
//  PushNotificationService. registerIfPossible()/didReceiveDeviceToken
//  aren't covered here: they drive KeychainService and NetworkService,
//  neither of which is injectable (both are static enums hitting real
//  Keychain/URLSession), so a real unit test would either need Keychain
//  entitlements in the test target or hit the network — out of scope for
//  this pass.
//

import Testing
import Foundation
@testable import Renewy

struct PushNotificationServiceTests {

    @Test("Converts device token Data to lowercase hex, matching what APNs expects")
    func encodesKnownBytesAsHex() {
        let tokenData = Data([0x00, 0xAB, 0xFF, 0x1A])
        #expect(PushNotificationService.hexString(from: tokenData) == "00abff1a")
    }

    @Test("Empty token data encodes to an empty string, not a crash")
    func encodesEmptyData() {
        #expect(PushNotificationService.hexString(from: Data()) == "")
    }

    @Test("A full 32-byte APNs token round-trips to exactly 64 lowercase hex characters")
    func encodesRealisticTokenLength() {
        let tokenData = Data(repeating: 0xFF, count: 32)
        let hex = PushNotificationService.hexString(from: tokenData)
        #expect(hex.count == 64)
        #expect(hex == String(repeating: "ff", count: 32))
        #expect(hex == hex.lowercased())
    }
}
