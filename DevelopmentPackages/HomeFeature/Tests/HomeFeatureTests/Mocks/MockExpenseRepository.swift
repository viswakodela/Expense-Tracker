//
//  MockExpenseRepository.swift
//  HomeFeature
//
//  Created by Viswa Kodela on 2026-05-03.
//

import Foundation
import ExpenseTrackerCore

final class MockExpenseRepository: ExpenseRepositoryType {

    private let variation: ExpenseRepositoryStubVariation

    init(variation: ExpenseRepositoryStubVariation) {
        self.variation = variation
    }

    func fetchExpenses(month: Int, year: Int, order: SortOrder) async throws -> [ExpenseDomain] {
        variation.fetchExpenses
    }

    func fetchOrphanedExpenses(between startDate: Date, and endDate: Date) async throws -> [ExpenseDomain] {
        if variation == .onlyOrphanedExpenses {
            return .orphanedExpensesMockDate
        }
        return []
    }

    func addExpense(_ expense: ExpenseTrackerCore.ExpenseDomain, month: Int, year: Int) async throws -> ExpenseDomain {
        variation.fetchExpenses.first ?? .init(amount: 0, category: .other, notes: nil)
    }

    func updateExpense(_ expense: ExpenseDomain) async throws {

    }

    func deleteExpense(id: UUID) async throws {

    }

    func deleteAllOrphanedExpenses(_ expenses: [ExpenseDomain]) async throws {

    }
}

extension MockExpenseRepository {
    enum ExpenseRepositoryStubVariation {
        case noExpenses
        case availableExpenses
        case onlyOrphanedExpenses
        case onTrackExpenses
        case nearLimitExpenses
        case overBudgetExpenses

        var fetchExpenses: [ExpenseDomain] {
            switch self {
            case .noExpenses:
                return []
            case .availableExpenses:
                return .expensesMockData
            case .onlyOrphanedExpenses:
                return .orphanedExpensesMockDate
            case .onTrackExpenses:
                return .onTrackExpensesMockData
            case .nearLimitExpenses:
                return .nearLimitExpensesMockData
            case .overBudgetExpenses:
                return .overBudgetExpensesMockData
            }
        }
    }
}
