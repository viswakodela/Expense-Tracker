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
        let dependencies = AppDataDependencies(
            expensesRepository: MockExpenseRepository(variation: .noExpenses),
            budgetMonthRepository: MockMonthlyBudgetRepository(variation: .noBudgetMonthAvailable)
        )
        let sut = MonthlyBudgetViewModel(budgetDomain: nil, dependencies: dependencies)
        sut.onViewAppear()

        #expect(sut.savedMonthlyBudget == nil)
        #expect(sut.isRollOverToggleOn == false)
        #expect(sut.presetBudgetAmounts.count == 4)
    }

    @Test
    func testUpdateMonthlyBudget() async throws {
        // Given
        let dependencies = AppDataDependencies(
            expensesRepository: MockExpenseRepository(variation: .noExpenses),
            budgetMonthRepository: MockMonthlyBudgetRepository(variation: .noBudgetMonthAvailable)
        )
        let budgetDomain: BudgetMonthDomain = .createMockBudgetMonth(month: 5, year: 2026, limit: 2000)
        let sut = MonthlyBudgetViewModel(budgetDomain: budgetDomain, dependencies: dependencies)

        // When
        sut.onViewAppear()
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
        // Given
        let dependencies = AppDataDependencies(
            expensesRepository: MockExpenseRepository(variation: .noExpenses),
            budgetMonthRepository: MockMonthlyBudgetRepository(variation: .noBudgetMonthAvailable)
        )
        let budgetDomain: BudgetMonthDomain = .createMockBudgetMonth(month: 5, year: 2026, limit: 2000)
        let sut = MonthlyBudgetViewModel(budgetDomain: budgetDomain, dependencies: dependencies)

        // When
        sut.onViewAppear()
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
        let mockExpenseRepo = MockExpenseRepository(variation: .onlyOrphanedExpenses)
        let dependencies = AppDataDependencies(
            expensesRepository: mockExpenseRepo,
            budgetMonthRepository: MockMonthlyBudgetRepository(variation: .budgetMonthAvailable)
        )
        let budgetDomainWithNoExpenses: BudgetMonthDomain = .createMockBudgetMonth(month: 5, year: 2026, limit: 2000, expenses: [])
        let sut = MonthlyBudgetViewModel(budgetDomain: budgetDomainWithNoExpenses, dependencies: dependencies)

        // When
        sut.onViewAppear()
        #expect(mockExpenseRepo.orphanedExpenses.isEmpty == false)

        // Then
        await sut.onTapOfSaveBudgetLimit()
        #expect(mockExpenseRepo.orphanedExpenses.isEmpty == true)
    }
}
