//
//  MonthlyBudgetViewModelTests.swift
//  HomeFeature
//
//  Created by Viswa Kodela on 2026-05-05.
//

import Testing
import ExpenseTrackerCore
@testable import HomeFeature

@MainActor
struct MonthlyBudgetViewModelTests {

    @Test
    func testAddMonthlyBudget() async throws {
        let sut: MonthlyBudgetViewModel = MonthlyBudgetViewModel(budgetDomain: nil)
        sut.onViewAppear()

        let mockExpenseRepo: ExpenseRepositoryType = MockExpenseRepository(variation: .noExpenses)
        let mockBudgetMonthRepo: BudgetMonthRepositoryType = MockMonthlyBudgetRepository(variation: .noBudgetMonthAvailable)
        sut.initializeDependencies(.init(expensesRepository: mockExpenseRepo, budgetMonthRepository: mockBudgetMonthRepo))
        #expect(sut.savedMonthlyBudget == nil)
        #expect(sut.isRollOverToggleOn == false)
        #expect(sut.presetBudgetAmounts.count == 4)
    }

    @Test
    func testUpdateMonthlyBudget() async throws {
        let mockExpenseRepo: ExpenseRepositoryType = MockExpenseRepository(variation: .noExpenses)
        let mockBudgetMonthRepo: BudgetMonthRepositoryType = MockMonthlyBudgetRepository(variation: .noBudgetMonthAvailable)

        // Given
        let budgetDomain: BudgetMonthDomain = .createMockBudgetMonth(month: 5, year: 2026, limit: 2000)
        let sut: MonthlyBudgetViewModel = MonthlyBudgetViewModel(budgetDomain: budgetDomain)

        // When
        sut.onViewAppear()
        sut.initializeDependencies(.init(expensesRepository: mockExpenseRepo, budgetMonthRepository: mockBudgetMonthRepo))
        #expect(sut.amount == 2000)
        let domain: BudgetMonthDomain = try #require(sut.savedMonthlyBudget)
        #expect(domain.year == 2026)
        #expect(domain.month == 5)
        #expect(sut.isRollOverToggleOn == false)

        // Then
        sut.onTapOfPreset(amount: 3000)
        sut.isRollOverToggleOn = true
        await sut.onTapOfSaveBudgetLimit()
        #expect(sut.amount == 3000)
        #expect(sut.isRollOverToggleOn == true)
    }

    @Test
    func invalidatePresetAmountsIfUserUpdateAmount() async throws {
        let mockExpenseRepo: ExpenseRepositoryType = MockExpenseRepository(variation: .noExpenses)
        let mockBudgetMonthRepo: BudgetMonthRepositoryType = MockMonthlyBudgetRepository(variation: .noBudgetMonthAvailable)

        // Given
        let budgetDomain: BudgetMonthDomain = .createMockBudgetMonth(month: 5, year: 2026, limit: 2000)
        let sut: MonthlyBudgetViewModel = MonthlyBudgetViewModel(budgetDomain: budgetDomain)
        // When
        sut.onViewAppear()
        sut.initializeDependencies(.init(expensesRepository: mockExpenseRepo, budgetMonthRepository: mockBudgetMonthRepo))
        sut.onTapOfPreset(amount: 5000)
        #expect(sut.selectedPresetBudgetAmount == 5000)
        sut.invalidatePresetSelectionIfNeeded(amount: 3000)
        #expect(sut.selectedPresetBudgetAmount == nil)
        #expect(sut.amount == 3000)
        #expect(sut.savedMonthlyBudget?.budgetStatus == .onTrack)
    }

    @Test
    func addingOrphanedExpensesToBudgetMonth() async throws {

        // Given
        let mockExpenseRepo: ExpenseRepositoryType = MockExpenseRepository(variation: .onlyOrphanedExpenses)
        let mockBudgetMonthRepo: BudgetMonthRepositoryType = MockMonthlyBudgetRepository(variation: .budgetMonthAvailable)

        // When
        let budgetDomainWithNoExpenses: BudgetMonthDomain = .createMockBudgetMonth(month: 5, year: 2026, limit: 2000, expenses: [])
        let sut: MonthlyBudgetViewModel = MonthlyBudgetViewModel(budgetDomain: budgetDomainWithNoExpenses)
        sut.onViewAppear()
        sut.initializeDependencies(.init(expensesRepository: mockExpenseRepo, budgetMonthRepository: mockBudgetMonthRepo))
        let mockExpRepo: MockExpenseRepository = try #require(mockExpenseRepo as? MockExpenseRepository)
        #expect(mockExpRepo.orphanedExpenses.isEmpty == false)

        // Then
        await sut.onTapOfSaveBudgetLimit()
        #expect(mockExpRepo.orphanedExpenses.isEmpty == true)
    }
}
