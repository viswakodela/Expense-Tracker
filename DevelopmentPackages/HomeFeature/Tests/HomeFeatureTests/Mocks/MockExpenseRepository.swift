//
//  MockExpenseRepository.swift
//  HomeFeature
//
//  Created by Viswa Kodela on 2026-05-03.
//

import Foundation
import ExpenseTrackerCore

final class MockExpenseRepository: ExpenseRepositoryType, @unchecked Sendable {

    private let variation: ExpenseRepositoryStubVariation
    private(set) var orphanedExpenses: [ExpenseDomain] = .orphanedExpensesMockDate

    init(variation: ExpenseRepositoryStubVariation) {
        self.variation = variation
    }

    func fetchExpenses(month: Int, year: Int, sortOption: ExpenseSortOption, fetchLimit: Int?) async throws -> [ExpenseDomain] {
        variation.fetchExpenses
    }

    func fetchOrphanedExpenses(between startDate: Date, and endDate: Date, sortOption: ExpenseTrackerCore.ExpenseSortOption, fetchLimit: Int?) async throws -> [ExpenseTrackerCore.ExpenseDomain] {
        if variation == .onlyOrphanedExpenses {
            return .orphanedExpensesMockDate
        }
        return []
    }

    func addExpense(_ expense: ExpenseTrackerCore.ExpenseDomain, month: Int, year: Int) async throws -> ExpenseDomain {
        variation.fetchExpenses.first ?? .init(amount: 0, category: .other, merchantName: "", notes: nil)
    }

    func updateExpense(_ expense: ExpenseDomain) async throws {

    }

    func deleteExpense(id: UUID) async throws {

    }

    func deleteAllOrphanedExpenses(_ expenses: [ExpenseDomain]) async throws {
        orphanedExpenses = []
    }

    func fetchDueRecurringExpenses(before date: Date) async throws -> [ExpenseTrackerCore.ExpenseDomain] {
        []
    }

    func updateNextOccurrence(id: UUID, to nextDate: Date) async throws {

    }

    func deactivateRecurring(id: UUID) async throws {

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
                return .mockExpenses()
            case .onlyOrphanedExpenses:
                return .orphanedExpensesMockDate
            case .onTrackExpenses:
                return .onTrackMockExpenses
            case .nearLimitExpenses:
                return .nearLimitMockExpenses
            case .overBudgetExpenses:
                return .overBudgetMockExpenses
            }
        }
    }
}
