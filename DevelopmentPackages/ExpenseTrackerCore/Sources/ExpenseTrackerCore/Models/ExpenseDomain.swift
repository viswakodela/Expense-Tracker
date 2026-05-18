//
//  ExpenseDomain.swift
//  ExpenseTrackerCore
//
//  Created by Viswa Kodela on 2026-04-28.
//

import Foundation
import Utilities

public struct ExpenseDomain: Identifiable, Sendable, Hashable {
    public let id: UUID
    public let amount: Double
    public let date: Date
    public let category: ExpenseCategory
    public let merchantName: String
    public let notes: String?

    // Recurring schedule fields — nil/false on one-off expenses
    public let recurringFrequency: RecurringFrequency?
    public let nextOccurrenceDate: Date?
    public let recurringIsActive: Bool

    public init(
        id: UUID = .init(),
        amount: Double,
        date: Date = .now,
        category: ExpenseCategory,
        merchantName: String,
        notes: String?,
        recurringFrequency: RecurringFrequency? = nil,
        nextOccurrenceDate: Date? = nil,
        recurringIsActive: Bool = false
    ) {
        self.id = id
        self.amount = amount
        self.date = date
        self.category = category
        self.merchantName = merchantName
        self.notes = notes
        self.recurringFrequency = recurringFrequency
        self.nextOccurrenceDate = nextOccurrenceDate
        self.recurringIsActive = recurringIsActive
    }
}

public extension [ExpenseDomain] {
    var totalSpent: Double {
        self.reduce(0) { $0 + $1.amount}
    }

    func averagePerDay(_ dateConverter: DateConverter) -> Double? {
        let calendar  = Calendar.current
        let date: Date = .now
        let year: Int = dateConverter.year(from: date)
        let month: Int = dateConverter.month(from: date)

        guard let startDate = calendar.date(from: DateComponents(year: year, month: month, day: 1)) else {
            return nil
        }
        let daysPassed = dateConverter.daysPassed(in: .now)
        guard daysPassed > 0 else {
            return 0
        }
        return totalSpent / Double(daysPassed)
    }
}
