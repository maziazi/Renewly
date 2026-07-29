//
//  OCRService.swift
//  Renewly
//

import Vision
import UIKit

/// A date extracted from a photographed document, plus enough context to
/// let the user confirm or correct it before saving (FR-C4 — OCR is never
/// trusted blindly).
struct OCRExtraction {
    let rawText: String
    let detectedDates: [Date]
    /// The best guess, pre-selected in the confirmation screen.
    var suggestedDueDate: Date? { detectedDates.first }
}

/// Wraps `VNRecognizeTextRequest` — runs entirely on-device, so a photo of
/// a warranty card or STNK never leaves the phone just to read a date off it.
enum OCRService {
    static func extract(from image: UIImage) async throws -> OCRExtraction {
        guard let cgImage = image.cgImage else {
            return OCRExtraction(rawText: "", detectedDates: [])
        }

        return try await withCheckedThrowingContinuation { continuation in
            let request = VNRecognizeTextRequest { request, error in
                if let error {
                    continuation.resume(throwing: error)
                    return
                }
                let observations = (request.results as? [VNRecognizedTextObservation]) ?? []
                let lines = observations.compactMap { $0.topCandidates(1).first?.string }
                let rawText = lines.joined(separator: "\n")
                let dates = DateExtractor.dates(in: rawText)
                continuation.resume(returning: OCRExtraction(rawText: rawText, detectedDates: dates))
            }
            request.recognitionLevel = .accurate
            request.usesLanguageCorrection = true
            // Indonesian documents (STNK, kartu garansi) are the primary
            // target; English is kept as a fallback for imported goods.
            request.recognitionLanguages = ["id-ID", "en-US"]

            let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])
            do {
                try handler.perform([request])
            } catch {
                continuation.resume(throwing: error)
            }
        }
    }
}

/// Looks for Indonesian-format dates in free text — `dd-mm-yyyy`,
/// `dd/mm/yyyy`, and `dd MMM yyyy` (e.g. "27 Jul 2026"), which is what
/// actually appears on an STNK or a printed receipt, unlike the ISO
/// format `NSDataDetector` is tuned for.
enum DateExtractor {
    private static let patterns: [(regex: String, format: String)] = [
        (#"\b(\d{1,2})[-/](\d{1,2})[-/](\d{4})\b"#, "dd-MM-yyyy"),
        (#"\b(\d{1,2})\s+(Jan|Feb|Mar|Apr|Mei|May|Jun|Jul|Agu|Aug|Sep|Okt|Oct|Nov|Des|Dec)[a-z]*\s+(\d{4})\b"#, "dd MMM yyyy")
    ]

    static func dates(in text: String) -> [Date] {
        var found: [Date] = []
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "id_ID")

        for (pattern, format) in patterns {
            guard let regex = try? NSRegularExpression(pattern: pattern, options: [.caseInsensitive]) else { continue }
            let range = NSRange(text.startIndex..., in: text)
            regex.enumerateMatches(in: text, range: range) { match, _, _ in
                guard let match, let matchRange = Range(match.range, in: text) else { return }
                formatter.dateFormat = format
                if let date = formatter.date(from: String(text[matchRange])) {
                    found.append(date)
                }
            }
        }
        return found.sorted()
    }
}
