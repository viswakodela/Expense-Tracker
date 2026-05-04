//
//  BudgetMonthDomain.swift
//  ExpenseTrackerCore
//
//  Created by Viswa Kodela on 2026-04-28.
//

import Foundation
import Utilities

public struct BudgetMonthDomain: Identifiable, Sendable, Equatable {
    public let id: String // "2026-04 {year-month}"
    public let month: Int
    public let year: Int
    public var limit: Double? // nil = no budget set
    public var rolloverEnabled: Bool
    public var rolloverAmount: Double?
    public var expenses: [ExpenseDomain]
    
    public init(
        month: Int,
        year: Int,
        limit: Double? = nil,
        rolloverEnabled: Bool = false,
        rolloverAmount: Double? = nil,
        expenses: [ExpenseDomain] = []
    ) {
        self.id = "\(year)-\(month.formatted(.number))"
        self.month = month
        self.year = year
        self.limit = limit
        self.rolloverEnabled = rolloverEnabled
        self.rolloverAmount = rolloverAmount
        self.expenses = expenses
    }
}

// MARK: Computed Properties
// These drive every number shown on the Home screen.
// Keep logic here — not in views — so Analytics can reuse it.

public extension BudgetMonthDomain {

    /// Sum of all expense amounts — hero card main figure
    var totalSpent: Double {
        expenses.reduce(0) { $0 + $1.amount }
    }

    var overSpentAmount: Double {
        if let limit {
            return totalSpent - limit
        }
        return totalSpent
    }

    /// Remaining budget — stat card "Remaining"
    /// Returns nil when no limit is set (budget removed)
    var remaining: Double? {
        guard let limit else { return nil }
        return max(limit - totalSpent, 0)
    }
    
    /// 0.0 – 1.0 — drives progress bar width and "xx% used" label
    /// Returns nil when no limit is set
    var percentageUsed: Double {
        guard let limit, limit > 0 else { return 0 }
        return Double(truncating: NSNumber(value: (totalSpent / limit)))
    }
    
    /// Daily average spend — stat card "Avg. per day"
    var averagePerDay: Double? {
        let calendar  = Calendar.current
        guard let startDate = calendar.date(from: DateComponents(year: year, month: month, day: 1)) else {
            return nil
        }
        let daysPassed = calendar.daysPassed(in: .now)
        guard daysPassed > 0 else {
            return 0
        }
        return totalSpent / Double(daysPassed)
    }
    
    /// Days left in this month — stat card "13 days left"
    var daysRemaining: Int {
        let calendar = Calendar.current
        let range = calendar.range(of: .day, in: .month, for: .now)!
        let today = calendar.component(.day, from: .now)
        return range.count - today
    }
    
    /// Semantic status label — "On track" / "Over budget"
    /// Returns nil when no limit is set
    var budgetStatus: BudgetStatus {
        switch percentageUsed {
        case ..<0.7: return .onTrack
        case ..<1.0: return .nearLimit
        default: return .overBudget
        }
    }

    var rollOverBudgetStatus: RollOverBudgetStatus {
        guard rolloverEnabled, let rolloverAmount else {
            return .none
        }

        if rolloverAmount > 0 {
            return .positive(rolloverAmount)
        } else if rolloverAmount < 0 {
            return .negative(rolloverAmount)
        } else {
            return .neutral
        }
    }

    var hasNoExpenses: Bool {
        expenses.isEmpty
    }

    /// Recent transactions sorted newest first — Home screen list
    var recentExpenses: [ExpenseDomain] {
        expenses.sorted { $0.date > $1.date }
    }
    
    /// Spending grouped by category — Analytics screen
    var spendingByCategory: [ExpenseCategory: Double] {
        Dictionary(grouping: expenses, by: \.category)
            .mapValues { $0.reduce(0) { $0 + $1.amount } }
    }
}
