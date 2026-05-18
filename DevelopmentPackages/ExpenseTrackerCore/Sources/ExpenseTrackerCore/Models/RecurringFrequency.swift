//
//  RecurringFrequency.swift
//  ExpenseTrackerCore
//
//  Created by Viswa Kodela on 2026-05-07.
//

import Foundation
import Utilities

public enum RecurringFrequency: String, Codable, CaseIterable, Identifiable, Hashable, Sendable {
    case daily = "Daily"
    case weekly = "Weekly"
    case biweekly = "Biweekly"
    case monthly = "Monthly"
    case yearly = "Yearly"

    public var id: String { rawValue }

    public func nextDate(after date: Date, calendar: Calendar = .current) -> Date {
        let components: DateComponents
        switch self {
        case .daily: components = DateComponents(day: 1)
        case .weekly: components = DateComponents(day: 7)
        case .biweekly: components = DateComponents(day: 14)
        case .monthly: components = DateComponents(month: 1)
        case .yearly: components = DateComponents(year: 1)
        }
        return calendar.date(byAdding: components, to: date) ?? date
    }
}
