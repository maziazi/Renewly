//
//  InlineErrorText.swift
//  Renewly
//

import SwiftUI

struct InlineErrorText: View {
    let message: String?

    var body: some View {
        if let message {
            Label(message, systemImage: "exclamationmark.circle.fill")
                .font(.footnote)
                .foregroundStyle(Theme.urgent)
        }
    }
}
