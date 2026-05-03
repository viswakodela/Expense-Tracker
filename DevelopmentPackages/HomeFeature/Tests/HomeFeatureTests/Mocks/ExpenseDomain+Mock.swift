//
//  ExpenseDomain+Mock.swift
//  HomeFeature
//
//  Created by Viswa Kodela on 2026-05-03.
//

import ExpenseTrackerCore
import Foundation

extension [ExpenseDomain] {
    static var expensesMockData: [ExpenseDomain] {
        var expenses: [ExpenseDomain] = []

        // Addition of 1 to 10
        for amount in 0...10 {
            expenses.append(
                .init(
                    amount: Double(amount),
                    date: Date.mockRandomDate(),
                    category: ExpenseCategory.allCases.randomElement() ?? .other,
                    notes: nil
                )
            )
        }
        return expenses
    }
    static var onTrackExpensesMockData: [ExpenseDomain] {
        expensesMockData
    }
    static var nearLimitExpensesMockData: [ExpenseDomain] {
        expensesMockData
    }
    static var overBudgetExpensesMockData: [ExpenseDomain] {
        expensesMockData + expensesMockData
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
                    notes: nil
                )
            )
        }
        return expenses
    }
}
