//
//  BudgetDomain+Mock.swift
//  HomeFeature
//
//  Created by Viswa Kodela on 2026-05-03.
//

import ExpenseTrackerCore

extension BudgetMonthDomain {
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
