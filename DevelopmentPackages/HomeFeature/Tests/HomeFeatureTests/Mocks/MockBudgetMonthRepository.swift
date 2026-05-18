//
//  MockBudgetMonthRepository.swift
//  HomeFeature
//
//  Created by Viswa Kodela on 2026-05-03.
//

import ExpenseTrackerCore
import Foundation

final class MockMonthlyBudgetRepository: BudgetMonthRepositoryType {
    

    private let variation: BudgetMonthStubVariation

    init (variation: BudgetMonthStubVariation) {
        self.variation = variation
    }

    func addBudgetMonth(_ budgetMonthDomain: ExpenseTrackerCore.BudgetMonthDomain) async throws -> BudgetMonthDomain {
        // Return the domain that was passed in so callers get back what they saved.
        budgetMonthDomain
    }

    func fetchBudgetFor(month: Int, year: Int) async throws -> BudgetMonthDomain? {
        variation.budgetMonth
    }

    func fetchAllMonths(sortOrder: SortOrder) async throws -> [BudgetMonthDomain] {
        []
    }

    func rollOver(currentMonth oldMonth: BudgetMonthDomain, to newMonth: Int, and year: Int) async throws -> BudgetMonthDomain {
        .createMockBudgetMonth(month: 5, year: 1, limit: nil)
    }

    func updateBudgetMonth(with budgetMonth: ExpenseTrackerCore.BudgetMonthDomain) async throws {

    }

    func updateRollover(_ enabled: Bool, month: Int, year: Int) async throws {

    }
}

extension MockMonthlyBudgetRepository {
    enum BudgetMonthStubVariation {
        case noBudgetMonthAvailable
        case budgetMonthAvailable
        case onTrackExpenses
        case nearLimitExpenses
        case overBudgetExpenses
        case rollOverEnabledBudgetMonth

        var budgetMonth: BudgetMonthDomain? {
            switch self {
            case .noBudgetMonthAvailable:
                return nil
            case .budgetMonthAvailable:
                return .createMockBudgetMonth(month: 5, year: 2026, limit: 2000)
            case .onTrackExpenses:
                return .createMockBudgetMonth(month: 5, year: 2026, limit: 2000, expenses: .onTrackMockExpenses)
            case .nearLimitExpenses:
                return .createMockBudgetMonth(month: 5, year: 2026, limit: 2000, expenses: .nearLimitMockExpenses)
            case .overBudgetExpenses:
                return .createMockBudgetMonth(month: 5, year: 2026, limit: 2000, expenses: .overBudgetMockExpenses)
            case .rollOverEnabledBudgetMonth:
                return .createMockBudgetMonth(month: 4, year: 2026, limit: 2000, rolloverEnabled: true, rolloverAmount: 200, expenses: .onTrackMockExpenses)
            }
        }
    }
}
