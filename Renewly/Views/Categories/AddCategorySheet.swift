//
//  AddCategorySheet.swift
//  Renewly
//
//  Opened from the "+" toolbar button on Rules — lets someone track a kind
//  of document Renewly didn't ship a default category for (season ticket,
//  pet vaccination, rented equipment, whatever).
//
//  SF Symbols has ~6,000 glyphs with no public runtime API to enumerate
//  them all, so "all of SF Symbols" isn't literally reachable here. This
//  ships a much larger curated set (~150, spanning categories well beyond
//  documents) plus a name search — if a symbol isn't in the grid, typing
//  its exact SF Symbol name still finds it, same as the search in Apple's
//  own SF Symbols app.
//

import SwiftUI

struct AddCategorySheet: View {
    let onCreate: (String, String) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var selectedIcon = Self.icons[0]
    @State private var searchText = ""

    private static let icons = [
        // Documents & identity
        "doc.text.fill", "doc.fill", "doc.plaintext.fill", "person.text.rectangle.fill",
        "text.book.closed.fill", "book.closed.fill", "newspaper.fill", "bookmark.fill",
        "signature", "checkmark.seal.fill", "seal.fill", "rectangle.and.pencil.and.ellipsis",
        "folder.fill", "archivebox.fill", "tray.full.fill", "list.clipboard.fill",
        // Vehicle & transport
        "car.fill", "car.side.fill", "bicycle", "bus.fill", "tram.fill", "airplane",
        "fuelpump.fill", "steeringwheel", "scooter", "ferry.fill", "parkingsign",
        // Finance
        "creditcard.fill", "banknote.fill", "dollarsign.circle.fill", "wallet.pass.fill",
        "chart.line.uptrend.xyaxis", "building.columns.fill", "cart.fill", "bag.fill",
        // Home & utilities
        "house.fill", "key.fill", "bolt.fill", "flame.fill", "drop.fill", "wifi",
        "wrench.and.screwdriver.fill", "hammer.fill", "paintbrush.fill", "lightbulb.fill",
        "washer.fill", "sofa.fill",
        // Subscriptions & tech
        "arrow.triangle.2.circlepath", "play.rectangle.fill", "tv.fill", "desktopcomputer",
        "laptopcomputer", "server.rack", "icloud.fill", "app.badge.fill", "gamecontroller.fill",
        "headphones", "camera.fill",
        // Health
        "heart.text.square.fill", "cross.case.fill", "pills.fill", "bandage.fill",
        "stethoscope", "figure.run", "figure.walk", "bed.double.fill", "eye.fill", "waveform.path.ecg",
        // Education
        "graduationcap.fill", "pencil", "ruler.fill", "backpack.fill", "studentdesk",
        // Pets & animals
        "pawprint.fill", "fish.fill", "tortoise.fill", "hare.fill",
        // Travel & leisure
        "suitcase.fill", "beach.umbrella.fill", "tent.fill", "map.fill", "globe",
        "ticket.fill", "camera.macro", "binoculars.fill",
        // Food & dining
        "fork.knife", "cup.and.saucer.fill", "birthday.cake.fill", "wineglass.fill",
        // Sports & fitness
        "sportscourt.fill", "dumbbell.fill", "figure.strengthtraining.traditional",
        "basketball.fill", "soccerball", "tennisball.fill",
        // Nature & weather
        "leaf.fill", "tree.fill", "sun.max.fill", "cloud.rain.fill", "snowflake",
        // People & family
        "person.fill", "person.2.fill", "person.3.fill", "figure.and.child.holdinghands",
        "gift.fill", "heart.fill",
        // Communication
        "phone.fill", "envelope.fill", "bubble.left.fill", "megaphone.fill",
        // Shipping & warranty
        "shippingbox.fill", "cube.box.fill", "box.truck.fill", "shield.fill",
        "checkmark.shield.fill", "exclamationmark.shield.fill",
        // Time & general
        "clock.fill", "calendar", "hourglass", "star.fill", "flag.fill", "tag.fill",
        "pin.fill", "bell.fill", "gearshape.fill", "lock.fill"
    ]

    private var filteredIcons: [String] {
        guard !searchText.trimmingCharacters(in: .whitespaces).isEmpty else { return Self.icons }
        let query = searchText.lowercased().replacingOccurrences(of: " ", with: ".")
        return Self.icons.filter { $0.contains(query) }
    }

    private let columns = [GridItem(.adaptive(minimum: 56), spacing: 12)]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    TextField("Category name", text: $name)
                        .textFieldStyle(.roundedBorder)

                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Text("Icon").font(.footnote.weight(.semibold)).foregroundStyle(Theme.textSecondary)
                            Spacer()
                            Text("\(filteredIcons.count) of \(Self.icons.count)")
                                .font(.caption2)
                                .foregroundStyle(Theme.textSecondary)
                        }

                        HStack(spacing: 8) {
                            Image(systemName: "magnifyingglass").foregroundStyle(Theme.textSecondary)
                            TextField("Search SF Symbol name (e.g. \"car\", \"tent\")", text: $searchText)
                                .textInputAutocapitalization(.never)
                                .autocorrectionDisabled()
                        }
                        .padding(10)
                        .background(Theme.surface, in: RoundedRectangle(cornerRadius: 10))
                    }

                    if filteredIcons.isEmpty {
                        Text("No matching symbol in the curated set — try the exact SF Symbol name.")
                            .font(.caption)
                            .foregroundStyle(Theme.textSecondary)
                            .padding(.vertical, 8)
                    } else {
                        LazyVGrid(columns: columns, spacing: 12) {
                            ForEach(filteredIcons, id: \.self) { icon in
                                Button {
                                    Haptics.selection()
                                    selectedIcon = icon
                                } label: {
                                    Image(systemName: icon)
                                        .font(.title3)
                                        .frame(width: 52, height: 52)
                                        .background(
                                            selectedIcon == icon ? Theme.brand : Theme.surface,
                                            in: RoundedRectangle(cornerRadius: 12)
                                        )
                                        .foregroundStyle(selectedIcon == icon ? Theme.textOnBrand : Theme.brand)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 12)
                                                .strokeBorder(Theme.surfaceBorder, lineWidth: selectedIcon == icon ? 0 : 1)
                                        )
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
                .padding(20)
            }
            .background(Theme.background)
            .navigationTitle("New Category")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        onCreate(name.trimmingCharacters(in: .whitespaces), selectedIcon)
                        dismiss()
                    }
                    .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }
}

#Preview {
    AddCategorySheet(onCreate: { _, _ in })
}
