//
//  ScheduleView.swift
//  Renewly
//

import SwiftUI

struct ScheduleView: View {
    @State private var viewModel = ScheduleViewModel()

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
                            Text("Choose which thresholds trigger a reminder for each category. Changes take effect on the next daily check — no update required.")
                                .font(.footnote)
                                .foregroundStyle(Theme.textSecondary)
                                .padding(.horizontal, 4)

                            ForEach(viewModel.categories) { category in
                                ScheduleEditorRow(category: category) { categoryId, days in
                                    Task { await viewModel.updateSchedule(categoryId: categoryId, daysBefore: days) }
                                }
                            }

                            InlineErrorText(message: viewModel.errorMessage)
                        }
                        .padding(20)
                    }
                    .background(Theme.background)
                }
            }
            .navigationTitle("Reminder Rules")
            .task { await viewModel.load() }
        }
        .tint(Theme.brand)
    }
}

#Preview {
    ScheduleView()
}
