//
//  CaptureViewModel.swift
//  Renewly
//

import UIKit
import Observation

@Observable
final class CaptureViewModel {
    var capturedImage: UIImage?
    var isExtracting = false
    var extraction: OCRExtraction?
    var errorMessage: String?

    // Fields the confirmation screen edits before save (FR-C4).
    var title: String = ""
    var dueDate: Date = .now
    var selectedCategoryId: String?

    var isSaving = false
    var didSave = false

    func setImage(_ image: UIImage) async {
        capturedImage = image
        isExtracting = true
        errorMessage = nil
        defer { isExtracting = false }

        do {
            let result = try await OCRService.extract(from: image)
            extraction = result
            if let suggested = result.suggestedDueDate {
                dueDate = suggested
                Haptics.success()
            }
        } catch {
            errorMessage = "Couldn't read the photo. You can still enter details manually."
        }
    }

    func save() async -> Bool {
        guard let categoryId = selectedCategoryId, !title.trimmingCharacters(in: .whitespaces).isEmpty else {
            errorMessage = "Give this item a title and pick a category."
            return false
        }

        struct Body: Encodable {
            let title: String
            let dueDate: Date
            let categoryId: String
            let rawOcrText: String?

            enum CodingKeys: String, CodingKey {
                case title
                case dueDate = "due_date"
                case categoryId = "category_id"
                case rawOcrText = "raw_ocr_text"
            }
        }

        isSaving = true
        errorMessage = nil
        defer { isSaving = false }

        if AppConfig.usesSampleData {
            try? await Task.sleep(for: .milliseconds(500))
            Haptics.success()
            didSave = true
            return true
        }

        do {
            let body = Body(title: title, dueDate: dueDate, categoryId: categoryId, rawOcrText: extraction?.rawText)
            let _: TrackableItem = try await NetworkService.shared.request("item-create", body: body)
            Haptics.success()
            didSave = true
            return true
        } catch {
            errorMessage = error.localizedDescription
            Haptics.error()
            return false
        }
    }

    func reset() {
        capturedImage = nil
        extraction = nil
        title = ""
        dueDate = .now
        selectedCategoryId = nil
        didSave = false
        errorMessage = nil
    }
}
