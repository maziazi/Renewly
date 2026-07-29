//
//  CaptureView.swift
//  Renewly
//
//  The moment the product's core value becomes visible: a photo goes in,
//  a due date comes out, with no manual typing required.
//

import SwiftUI

struct CaptureView: View {
    let categories: [ItemCategory]
    let onFinished: () -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var viewModel = CaptureViewModel()
    @State private var showingPicker = false

    var body: some View {
        NavigationStack {
            Group {
                if let image = viewModel.capturedImage {
                    ScrollView {
                        VStack(spacing: 20) {
                            Image(uiImage: image)
                                .resizable()
                                .scaledToFit()
                                .frame(maxHeight: 220)
                                .clipShape(RoundedRectangle(cornerRadius: Theme.Radius.card))
                                .padding(.top, 12)

                            if viewModel.isExtracting {
                                ProgressView("Reading document…")
                                    .tint(Theme.brand)
                                    .padding(.vertical, 20)
                            } else {
                                confirmationForm
                            }
                        }
                        .padding(20)
                    }
                } else {
                    emptyCaptureState
                }
            }
            .background(Theme.background)
            .navigationTitle("Scan Item")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
            .sheet(isPresented: $showingPicker) {
                PhotoPicker { image in
                    Task { await viewModel.setImage(image) }
                }
            }
            .onChange(of: viewModel.didSave) { _, saved in
                if saved {
                    onFinished()
                    dismiss()
                }
            }
        }
        .tint(Theme.brand)
    }

    private var emptyCaptureState: some View {
        ContentUnavailableView {
            Label("Scan a Document", systemImage: "doc.viewfinder")
                .foregroundStyle(Theme.brand)
        } description: {
            Text("Photograph a warranty card, STNK, or ID document — Renewly reads the date automatically.")
        } actions: {
            Button("Take Photo") { showingPicker = true }
                .buttonStyle(.borderedProminent)
                .foregroundStyle(Theme.textOnBrand)
        }
    }

    @ViewBuilder
    private var confirmationForm: some View {
        VStack(alignment: .leading, spacing: 18) {
            if let extraction = viewModel.extraction, extraction.suggestedDueDate != nil {
                Label("Date detected automatically", systemImage: "checkmark.seal.fill")
                    .font(.footnote.weight(.medium))
                    .foregroundStyle(Theme.safe)
            } else if viewModel.extraction != nil {
                Label("Couldn't detect a date — enter it manually", systemImage: "hand.point.up.left.fill")
                    .font(.footnote.weight(.medium))
                    .foregroundStyle(Theme.soon)
            }

            TextField("Title", text: $viewModel.title)
                .textFieldStyle(.roundedBorder)

            Picker("Category", selection: $viewModel.selectedCategoryId) {
                Text("Choose one").tag(String?.none)
                ForEach(categories) { category in
                    Label(category.name, systemImage: category.iconSymbol).tag(String?.some(category.id))
                }
            }
            .pickerStyle(.menu)

            DatePicker("Due date", selection: $viewModel.dueDate, displayedComponents: .date)

            InlineErrorText(message: viewModel.errorMessage)

            Button {
                Haptics.impact()
                Task { await viewModel.save() }
            } label: {
                if viewModel.isSaving {
                    ProgressView().frame(maxWidth: .infinity)
                } else {
                    Text("Save").frame(maxWidth: .infinity).foregroundStyle(Theme.textOnBrand)
                }
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .disabled(viewModel.isSaving)
        }
    }
}

#Preview {
    CaptureView(categories: SampleData.categories, onFinished: {})
}
