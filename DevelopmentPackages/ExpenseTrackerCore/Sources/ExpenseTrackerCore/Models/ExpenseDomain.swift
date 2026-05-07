//
//  ExpenseDomain.swift
//  ExpenseTrackerCore
//
//  Created by Viswa Kodela on 2026-04-28.
//

import Foundation

public struct ExpenseDomain: Identifiable, Sendable, Hashable {
    public let id: UUID
    public let amount: Double
    public let date: Date
    public let category: ExpenseCategory
    public let merchantName: String
    public let notes: String?

    public init(
        id: UUID = .init(),
        amount: Double,
        date: Date = .now,
        category: ExpenseCategory,
        merchantName: String,
        notes: String?
    ) {
        self.id = id
        self.amount = amount
        self.date = date
        self.category = category
        self.merchantName = merchantName
        self.notes = notes
    }
}

public extension [ExpenseDomain] {
    var totalSpent: Double {
        self.reduce(0) { $0 + $1.amount}
    }

    var averagePerDay: Double? {
        let calendar  = Calendar.current
        let date: Date = .now
        let year: Int  = calendar.year(from: date)
        let month: Int = calendar.month(from: date)

        guard let startDate = calendar.date(from: DateComponents(year: year, month: month, day: 1)) else {
            return nil
        }
        let daysPassed = calendar.daysPassed(in: .now) // calendar.dateComponents([.day], from: startDate, to: .now).day ?? 1
        guard daysPassed > 0 else {
            return 0
        }
        return totalSpent / Double(daysPassed)
    }
}
