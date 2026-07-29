//
//  DateExtractorTests.swift
//  RenewlyTests
//
//  Exercises the regex-based date parsing OCR text actually produces —
//  not idealized ISO strings. These formats are what really appears on
//  an STNK or a printed receipt.
//

import Testing
import Foundation
@testable import Renewy

struct DateExtractorTests {

    @Test("Extracts a dash-separated date embedded in surrounding OCR noise")
    func extractsDashDate() {
        let text = "STNK BERLAKU S/D\n27-07-2026\nPLAT B 1234 XYZ"
        let dates = DateExtractor.dates(in: text)
        #expect(!dates.isEmpty)

        let components = Calendar.current.dateComponents([.day, .month, .year], from: dates[0])
        #expect(components.day == 27)
        #expect(components.month == 7)
        #expect(components.year == 2026)
    }

    @Test("Extracts a slash-separated date")
    func extractsSlashDate() {
        let dates = DateExtractor.dates(in: "Expiry: 15/08/2026")
        #expect(!dates.isEmpty)
        let components = Calendar.current.dateComponents([.day, .month], from: dates[0])
        #expect(components.day == 15)
        #expect(components.month == 8)
    }

    @Test("Extracts an abbreviated-month date like a warranty card would print")
    func extractsAbbreviatedMonthDate() {
        let dates = DateExtractor.dates(in: "Garansi berlaku hingga 27 Jul 2026")
        #expect(!dates.isEmpty)
        let components = Calendar.current.dateComponents([.year], from: dates[0])
        #expect(components.year == 2026)
    }

    @Test("Returns an empty array — not a crash — when no date-like text exists")
    func noDateFoundReturnsEmpty() {
        let dates = DateExtractor.dates(in: "Random receipt text with no dates at all")
        #expect(dates.isEmpty)
    }

    @Test("Multiple dates in the same document are all captured and sorted")
    func multipleDatesAreSortedAscending() {
        let text = "Issued 01-01-2026, expires 31-12-2026"
        let dates = DateExtractor.dates(in: text)
        #expect(dates.count == 2)
        #expect(dates[0] < dates[1])
    }
}
