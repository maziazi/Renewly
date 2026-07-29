//
//  RenewlyApp.swift
//  Renewly
//
//  Created by Muhamad Azis on 28/07/26.
//

import SwiftUI

@main
struct RenewlyApp: App {
    @State private var authService = AuthService()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(authService)
        }
    }
}
