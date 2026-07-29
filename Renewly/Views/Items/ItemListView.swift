//
//  ItemListView.swift
//  Renewly
//

import SwiftUI

struct ItemListView: View {
    @State private var viewModel = ItemListViewModel()
    @State private var showingCapture = false

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.isLoading && viewModel.items.isEmpty {
                    ProgressView("Loading…")
                        .tint(Theme.brand)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .background(Theme.background)
                } else if let errorMessage = viewModel.errorMessage, viewModel.items.isEmpty {
                    ContentUnavailableView {
                        Label("Couldn't Load Items", systemImage: "wifi.slash")
                            .foregroundStyle(Theme.brand)
                    } description: {
                        Text(errorMessage)
                    } actions: {
                        Button("Retry") { Task { await viewModel.load() } }
                            .buttonStyle(.borderedProminent)
                            .foregroundStyle(Theme.textOnBrand)
                    }
                    .background(Theme.background)
                } else if viewModel.items.isEmpty {
                    ContentUnavailableView {
                        Label("Nothing Tracked Yet", systemImage: "clock.badge.checkmark")
                            .foregroundStyle(Theme.brand)
                    } description: {
                        Text("Scan a document or warranty card to start tracking its deadline.")
                    } actions: {
                        Button("Scan Something") { showingCapture = true }
                            .buttonStyle(.borderedProminent)
                            .foregroundStyle(Theme.textOnBrand)
                    }
                    .background(Theme.background)
                } else {
                    List {
                        ForEach(viewModel.itemsByUrgency, id: \.level) { group in
                            Section {
                                ForEach(group.items) { item in
                                    ZStack {
                                        // An invisible NavigationLink drives
                                        // the tap/navigation; its own label
                                        // (and the disclosure chevron List
                                        // would otherwise draw for it) stays
                                        // empty, so the only visible chevron
                                        // is the one drawn inside the card.
                                        NavigationLink(value: item) { EmptyView() }
                                            .opacity(0)

                                        // Urgent needs attention, so it stays
                                        // full-size. Lower tiers can hold many
                                        // items at once, so they compress into
                                        // dense rows instead — a fixed card
                                        // size for every tier would either
                                        // waste space here or feel cramped there.
                                        if group.level == .urgent {
                                            ItemCard(item: item)
                                        } else {
                                            ItemRowCompact(item: item)
                                        }
                                    }
                                    .listRowInsets(EdgeInsets(
                                        top: group.level == .urgent ? 6 : 3,
                                        leading: 16,
                                        bottom: group.level == .urgent ? 6 : 3,
                                        trailing: 16
                                    ))
                                    .listRowBackground(Color.clear)
                                    .listRowSeparator(.hidden)
                                    .swipeActions(edge: .trailing) {
                                        Button("Resolved", systemImage: "checkmark") {
                                            Task { await viewModel.markResolved(item) }
                                        }
                                        .tint(Theme.safe)
                                    }
                                }
                            } header: {
                                Text(group.level.label)
                                    .foregroundStyle(group.level.color)
                            }
                        }
                    }
                    .listStyle(.plain)
                    .environment(\.defaultMinListRowHeight, 0)
                    .scrollContentBackground(.hidden)
                    .background(Theme.background)
                    .refreshable { await viewModel.load() }
                    // A resolved item disappearing should feel like a
                    // deliberate action landing, not a row snapping out —
                    // matches the spring used everywhere else (the Wallet
                    // reveal, the urgency ring fill).
                    .animation(Theme.springy, value: viewModel.items)
                }
            }
            .navigationTitle("Renewly")
            .navigationDestination(for: TrackableItem.self) { item in
                ItemDetailView(item: item)
            }
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        showingCapture = true
                    } label: {
                        Label("Scan", systemImage: "camera.fill")
                    }
                }
            }
            .sheet(isPresented: $showingCapture) {
                CaptureView(categories: viewModel.categories) {
                    Task { await viewModel.load() }
                }
            }
            .task { await viewModel.load() }
        }
        .tint(Theme.brand)
    }
}

#Preview {
    ItemListView()
}
