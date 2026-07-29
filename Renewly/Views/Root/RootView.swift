//
//  RootView.swift
//  Renewly
//

import SwiftUI

struct RootView: View {
    @Environment(AuthService.self) private var authService

    var body: some View {
        Group {
            if !AppConfig.isAuthenticationEnabled || authService.isAuthenticated {
                MainTabView()
            } else {
                AuthView()
            }
        }
        .animation(.default, value: authService.isAuthenticated)
    }
}

#Preview {
    RootView().environment(AuthService())
}
