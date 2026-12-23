//
//  Mocks.swift
//  ExpenseTrackerCore
//
//  Created by Viswa Kodela on 2026-05-05.
//

import Foundation

// MARK: - BudgetMonthDomain

public extension BudgetMonthDomain {
    static func createMockBudgetMonth(
        month: Int,
        year: Int,
        limit: Double?,
        rolloverEnabled: Bool = false,
        rolloverAmount: Double? = nil,
        expenses: [ExpenseDomain] = []
    ) -> BudgetMonthDomain {
        .init(
            month: month,
            year: year,
            limit: limit,
            rolloverEnabled: rolloverEnabled,
            rolloverAmount: rolloverAmount,
            expenses: expenses
        )
    }
}

// MARK: - [ExpenseDomain]

#if DEBUG
public extension [ExpenseDomain] {

    /// Produces exactly `count` expenses with deterministic amounts ($10, $20 … $count*10)
    /// and categories cycling through all cases in declaration order. No $0 amounts.
    static func mockExpenses(count: Int = 10) -> [ExpenseDomain] {
        let categories = ExpenseCategory.allCases
        return (1...Swift.max(1, count)).map { index in
            ExpenseDomain(
                amount: Double(index * 10),
                date: .currentMonthMockDate,
                category: categories[(index - 1) % categories.count],
                merchantName: "Merchant \(index)",
                notes: nil
            )
        }
    }

    /// Total: $55 — 2.75% of a $2,000 limit. Budget status: on track.
    static var onTrackMockExpenses: [ExpenseDomain] {
        [
            ExpenseDomain(amount: 25, date: .currentMonthMockDate, category: .food,          merchantName: "Grocery Store",  notes: nil),
            ExpenseDomain(amount: 15, date: .currentMonthMockDate, category: .transport,     merchantName: "Gas Station",    notes: nil),
            ExpenseDomain(amount: 15, date: .currentMonthMockDate, category: .other,         merchantName: "Amazon",         notes: nil),
        ]
    }

    /// Total: $1,830 — 91.5% of a $2,000 limit. Budget status: near limit.
    static var nearLimitMockExpenses: [ExpenseDomain] {
        [
            ExpenseDomain(amount: 800, date: .currentMonthMockDate, category: .housing,       merchantName: "Rent",           notes: nil),
            ExpenseDomain(amount: 450, date: .currentMonthMockDate, category: .food,          merchantName: "Groceries",      notes: nil),
            ExpenseDomain(amount: 280, date: .currentMonthMockDate, category: .entertainment, merchantName: "Dining Out",     notes: nil),
            ExpenseDomain(amount: 200, date: .currentMonthMockDate, category: .transport,     merchantName: "Uber",           notes: nil),
            ExpenseDomain(amount: 100, date: .currentMonthMockDate, category: .health,        merchantName: "Pharmacy",       notes: nil),
        ]
    }

    /// Total: $2,485 — 124.25% of a $2,000 limit. Budget status: over budget.
    static var overBudgetMockExpenses: [ExpenseDomain] {
        [
            ExpenseDomain(amount: 1200, date: .currentMonthMockDate, category: .housing,       merchantName: "Rent",            notes: nil),
            ExpenseDomain(amount:  600, date: .currentMonthMockDate, category: .food,          merchantName: "Groceries",       notes: nil),
            ExpenseDomain(amount:  400, date: .currentMonthMockDate, category: .entertainment, merchantName: "Concert Tickets", notes: nil),
            ExpenseDomain(amount:  200, date: .currentMonthMockDate, category: .transport,     merchantName: "Car Service",     notes: nil),
            ExpenseDomain(amount:   85, date: .currentMonthMockDate, category: .health,        merchantName: "Doctor Visit",    notes: nil),
        ]
    }

    /// Total: $15 — three small expenses with no associated budget month.
    static var orphanedMockExpenses: [ExpenseDomain] {
        [
            ExpenseDomain(amount: 5, date: .currentMonthMockDate, category: .food,      merchantName: "Coffee",   notes: nil),
            ExpenseDomain(amount: 5, date: .currentMonthMockDate, category: .transport, merchantName: "Bus Fare", notes: nil),
            ExpenseDomain(amount: 5, date: .currentMonthMockDate, category: .other,     merchantName: "Misc",     notes: nil),
        ]
    }
}

// MARK: - Date helpers

public extension Date {

    /// The first day of the current calendar month — keeps mock expense dates inside
    /// the same month as `.now` so date-range filters work correctly in tests.
    static var currentMonthMockDate: Date {
        let calendar = Calendar.current
        var components = calendar.dateComponents([.year, .month], from: .now)
        components.day = 1
        return calendar.date(from: components) ?? .now
    }
}
#endif
