//
//  Mocks.swift
//  HomeFeature
//
//  Created by Viswa Kodela on 2026-05-05.
//

import ExpenseTrackerCore
import Foundation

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

#if DEBUG
extension [ExpenseDomain] {
    public static func mockExpenses(count: Int = 10) -> [ExpenseDomain] {
        var expenses: [ExpenseDomain] = []

        // Addition of 1 to 10
        for amount in 0...count {
            expenses.append(
                .init(
                    amount: Double(amount),
                    date: Calendar.current.date(from: Date.mockDateOfApril2nd) ?? .now,
                    category: ExpenseCategory.allCases.randomElement() ?? .other,
                    merchantName: "Test \(amount)",
                    notes: nil
                )
            )
        }
        return expenses
    }

    public static var onTrackMockExpenses: [ExpenseDomain] {
        .mockExpenses(count: 10)
    }

    public static var nearLimitMockExpenses: [ExpenseDomain] {
        .mockExpenses(count: 60)
    }

    public static var overBudgetMockExpenses: [ExpenseDomain] {
        .mockExpenses(count: 70)
    }
}
#endif

extension Date {

    // April 2 2026 mock date
    static var mockDateOfApril2nd: DateComponents {
        var components = DateComponents()
        components.month = 4 // April
        components.day = 2
        components.year = 2026
        return components
    }
}
