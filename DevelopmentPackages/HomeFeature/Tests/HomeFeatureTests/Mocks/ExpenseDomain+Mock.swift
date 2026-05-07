//
//  ExpenseDomain+Mock.swift
//  HomeFeature
//
//  Created by Viswa Kodela on 2026-05-03.
//

import ExpenseTrackerCore
import Foundation

#if DEBUG
extension [ExpenseDomain] {
    static func mockExpenses(count: Int = 10) -> [ExpenseDomain] {
        var expenses: [ExpenseDomain] = []

        // Addition of 1 to 10
        for amount in 0...count {
            expenses.append(
                .init(
                    amount: Double(amount),
                    date: Calendar.current.date(from: Date.mockDateOfApril2nd) ?? .now,
                    category: ExpenseCategory.allCases.randomElement() ?? .other,
                    merchantName: "", notes: nil
                )
            )
        }
        return expenses
    }

    static var onTrackMockExpenses: [ExpenseDomain] {
        .mockExpenses(count: 10)
    }

    static var nearLimitMockExpenses: [ExpenseDomain] {
        .mockExpenses(count: 60)
    }

    static var overBudgetMockExpenses: [ExpenseDomain] {
        .mockExpenses(count: 70)
    }

    static var orphanedExpensesMockDate: [ExpenseDomain] {
        var expenses: [ExpenseDomain] = []

        // Addition of 1 to 5
        for amount in 0...5 {
            expenses.append(
                .init(
                    amount: Double(amount),
                    date: Date.mockRandomDate(),
                    category: ExpenseCategory.allCases.randomElement() ?? .other,
                    merchantName: "", notes: nil
                )
            )
        }
        return expenses
    }
}
#endif

