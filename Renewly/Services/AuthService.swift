//
//  AuthService.swift
//  Renewly
//

import Foundation
import Observation

@Observable
final class AuthService {
    private(set) var currentUser: User?

    var isAuthenticated: Bool { currentUser != nil }

    func signUp(email: String, password: String) async throws {
        struct Body: Encodable { let email: String; let password: String }
        let user: User = try await NetworkService.shared.request(
            "auth-signup", body: Body(email: email, password: password), authorized: false
        )
        persist(user)
    }

    func signIn(email: String, password: String) async throws {
        struct Body: Encodable { let email: String; let password: String }
        let user: User = try await NetworkService.shared.request(
            "auth-signin", body: Body(email: email, password: password), authorized: false
        )
        persist(user)
    }

    func signOut() {
        KeychainService.clearToken()
        currentUser = nil
    }

    private func persist(_ user: User) {
        KeychainService.saveToken(user.token)
        currentUser = user
        Task { await PushNotificationService.registerIfPossible() }
    }
}
