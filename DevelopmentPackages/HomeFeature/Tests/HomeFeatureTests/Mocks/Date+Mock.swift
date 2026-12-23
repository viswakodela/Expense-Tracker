//
//  Date+Mock.swift
//  HomeFeature
//
//  Created by Viswa Kodela on 2026-05-03.
//
//  Note: Date.currentMonthMockDate is defined in ExpenseTrackerCore/Mocks/Mocks.swift.
//  The helpers below are kept for any test that explicitly needs a fixed past date.
//

import Foundation

extension Date {

    /// April 2, 2026 — use when a test needs a specific fixed date in the past.
    static var mockDateOfApril2nd: DateComponents {
        var components = DateComponents()
        components.month = 4
        components.day = 2
        components.year = 2026
        return components
    }

    /// April 30, 2026 — end-of-month past date for edge-case tests.
    static var mockDateOfApril30th: DateComponents {
        var components = DateComponents()
        components.month = 4
        components.day = 30
        components.year = 2026
        return components
    }
}
