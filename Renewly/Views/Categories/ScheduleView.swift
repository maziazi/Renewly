//
//  ScheduleView.swift
//  Renewly
//

import SwiftUI

struct ScheduleView: View {
    @State private var viewModel = ScheduleViewModel()
    @State private var itemsViewModel = ItemListViewModel()
    @State private var editingCategory: ItemCategory?
    @State private var showingAddCategory = false

    private let columns = [GridItem(.adaptive(minimum: 150), spacing: 12)]

    /// How many tracked items currently fall under each category — the
    /// research breakdown surfaced inside each category's editor sheet.
    private func items(in categoryId: String) -> [TrackableItem] {
        itemsViewModel.items.filter { $0.categoryId == categoryId }
    }

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.isLoading && viewModel.categories.isEmpty {
                    ProgressView("Loading categories…")
                        .tint(Theme.brand)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .background(Theme.background)
                } else if let errorMessage = viewModel.errorMessage, viewModel.categories.isEmpty {
                    ContentUnavailableView {
                        Label("Couldn't Load Rules", systemImage: "wifi.slash")
                            .foregroundStyle(Theme.brand)
                    } description: {
                        Text(errorMessage)
                    } actions: {
                        Button("Retry") { Task { await viewModel.load() } }
                            .buttonStyle(.borderedProminent)
                            .foregroundStyle(Theme.textOnBrand)
                    }
                    .background(Theme.background)
                } else {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 14) {
                            Text("Tap a category to set which thresholds trigger a reminder.")
                                .font(.footnote)
                                .foregroundStyle(Theme.textSecondary)
                                .padding(.horizontal, 4)

                            LazyVGrid(columns: columns, spacing: 12) {
                                ForEach(viewModel.categories) { category in
                                    Button {
                                        Haptics.selection()
                                        editingCategory = category
                                    } label: {
                                        CategoryTile(category: category, trackedCount: items(in: category.id).count)
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                        .padding(20)
                    }
                    .background(Theme.background)
                }
            }
            .navigationTitle("Reminder Rules")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        Haptics.impact()
                        showingAddCategory = true
                    } label: {
                        Label("Add Category", systemImage: "plus")
                    }
                }
            }
            .task {
                await viewModel.load()
                await itemsViewModel.load()
            }
            .sheet(isPresented: $showingAddCategory) {
                AddCategorySheet { name, icon in
                    Task { await viewModel.createCategory(name: name, iconSymbol: icon) }
                }
            }
            .sheet(item: $editingCategory) { category in
                NavigationStack {
                    ScrollView {
                        VStack(spacing: 20) {
                            ScheduleEditorRow(category: category) { categoryId, days in
                                Task {
                                    await viewModel.updateSchedule(categoryId: categoryId, daysBefore: days)
                                    editingCategory = nil
                                }
                            }

                            CategoryBreakdownSection(items: items(in: category.id))
                        }
                        .padding(20)
                    }
                    .background(Theme.background)
                    .navigationTitle(category.name)
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar {
                        ToolbarItem(placement: .cancellationAction) {
                            Button("Close") { editingCategory = nil }
                        }
                    }
                    .presentationDetents([.medium, .large])
                }
            }
        }
        .tint(Theme.brand)
    }
}

#Preview {
    ScheduleView()
}
