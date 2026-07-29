//
//  UrgencyLevelTests.swift
//  RenewlyTests
//

import Testing
@testable import Renewy

struct UrgencyLevelTests {

    @Test("Boundary: exactly 7 days is soon, not urgent")
    func sevenDaysIsSoon() {
        #expect(UrgencyLevel(daysRemaining: 7).label == "Soon")
    }

    @Test("Boundary: exactly 6 days is urgent")
    func sixDaysIsUrgent() {
        #expect(UrgencyLevel(daysRemaining: 6).label == "Urgent")
    }

    @Test("Boundary: exactly 30 days is on track, not soon")
    func thirtyDaysIsSafe() {
        #expect(UrgencyLevel(daysRemaining: 30).label == "On Track")
    }

    @Test("Boundary: exactly 29 days is soon")
    func twentyNineDaysIsSoon() {
        #expect(UrgencyLevel(daysRemaining: 29).label == "Soon")
    }

    @Test("Overdue (negative days) is urgent, not a crash or an unrelated tier")
    func overdueIsUrgent() {
        #expect(UrgencyLevel(daysRemaining: -5).label == "Urgent")
    }

    @Test("Ring progress is full (1.0) once overdue")
    func ringFullWhenOverdue() {
        #expect(UrgencyLevel.ringProgress(daysRemaining: -3) == 1.0)
    }

    @Test("Ring progress is empty (0.0) at 30+ days, not negative")
    func ringEmptyBeyondThirtyDays() {
        #expect(UrgencyLevel.ringProgress(daysRemaining: 90) == 0.0)
    }

    @Test("Ring progress at the midpoint (15 of 30 days) is roughly half full")
    func ringHalfAtMidpoint() {
        let progress = UrgencyLevel.ringProgress(daysRemaining: 15)
        #expect(abs(progress - 0.5) < 0.01)
    }
}
