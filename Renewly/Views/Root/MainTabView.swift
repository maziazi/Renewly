//
//  MainTabView.swift
//  Renewly
//

import SwiftUI

struct MainTabView: View {
    @State private var selection = 0
    var body: some View {
        TabView(selection: $selection) {
            Tab("Items", systemImage: "clock.badge.checkmark", value: 0) {
                ItemListView()
            }
            Tab("Rules", systemImage: "slider.horizontal.3", value: 1) {
                ScheduleView()
            }
            Tab("Profile", systemImage: "person.crop.circle", value: 2) {
                ProfileView()
            }
        }
        .tint(Theme.brand)
    }
}

#Preview {
    MainTabView().environment(AuthService())
}
