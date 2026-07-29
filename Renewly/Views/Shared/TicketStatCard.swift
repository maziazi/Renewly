//
//  TicketStatCard.swift
//  Renewly
//
//  The Profile dashboard's signature element — a stat card shaped like a
//  perforated ticket stub, tying the "redeem before it expires" feeling
//  of the whole app into the one screen that had no visual identity at
//  all. The notches are two background-colored circles punched into the
//  card's left/right edges, with a dashed divider marking the "tear line".
//

import SwiftUI

struct TicketStatCard: View {
    let value: String
    let label: String

    var body: some View {
        VStack(spacing: 6) {
            Text(value)
                .font(.title.weight(.bold))
                .foregroundStyle(Theme.textPrimary)
                .contentTransition(.numericText())
                .minimumScaleFactor(0.6)
                .lineLimit(1)

            Divider()
                .overlay(Theme.surfaceBorder)
                .padding(.horizontal, 4)

            Text(label)
                .font(.caption2.weight(.medium))
                .foregroundStyle(Theme.textSecondary)
                .multilineTextAlignment(.center)
                .lineLimit(2)
        }
        .padding(.vertical, 14)
        .padding(.horizontal, 10)
        .frame(maxWidth: .infinity)
        .frame(height: 92)
        .background(Theme.surface, in: RoundedRectangle(cornerRadius: Theme.Radius.card))
        .overlay(
            RoundedRectangle(cornerRadius: Theme.Radius.card)
                .strokeBorder(Theme.surfaceBorder, lineWidth: 1)
        )
        .overlay(alignment: .leading) {
            Circle().fill(Theme.background).frame(width: 14).offset(x: -7)
        }
        .overlay(alignment: .trailing) {
            Circle().fill(Theme.background).frame(width: 14).offset(x: 7)
        }
    }
}

#Preview {
    HStack(spacing: 12) {
        TicketStatCard(value: "4", label: "Tracked")
        TicketStatCard(value: "1", label: "Urgent now")
        TicketStatCard(value: "Identitas", label: "Top category")
    }
    .padding()
    .background(Theme.background)
}
