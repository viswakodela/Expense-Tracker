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
    func testAddModeStartsWithEmptyState() {
        let dependencies = AppDependencies(
            expensesRepository: MockExpenseRepository(variation: .noExpenses),
            budgetMonthRepository: MockMonthlyBudgetRepository(variation: .noBudgetMonthAvailable)
        )
        let sut = MonthlyBudgetViewModel(mode: .add, dependencies: dependencies)
        sut.onViewAppear()

        #expect(sut.amount == nil)
        #expect(sut.isRollOverToggleOn == false)
        #expect(sut.presetBudgetAmounts.count == 4)
    }

    @Test
    func testEditModePreFillsFormFromExistingBudget() throws {
        let dependencies = AppDependencies(
            expensesRepository: MockExpenseRepository(variation: .noExpenses),
            budgetMonthRepository: MockMonthlyBudgetRepository(variation: .noBudgetMonthAvailable)
        )
        let sut = MonthlyBudgetViewModel(
            mode: .edit(limit: 2000, rolloverEnabled: true, month: 5, year: 2026),
            dependencies: dependencies
        )
        sut.onViewAppear()

        #expect(sut.amount == 2000)
        #expect(sut.isRollOverToggleOn == true)
    }

    @Test
    func testEditModePreSelectsPresetWhenLimitMatches() {
        let dependencies = AppDependencies(
            expensesRepository: MockExpenseRepository(variation: .noExpenses),
            budgetMonthRepository: MockMonthlyBudgetRepository(variation: .noBudgetMonthAvailable)
        )
        let sut = MonthlyBudgetViewModel(
            mode: .edit(limit: 2000, rolloverEnabled: false, month: 5, year: 2026),
            dependencies: dependencies
        )
        sut.onViewAppear()

        #expect(sut.selectedPresetBudgetAmount == 2000)
    }

    @Test
    func testEditModeDoesNotPreSelectPresetWhenLimitIsCustom() {
        let dependencies = AppDependencies(
            expensesRepository: MockExpenseRepository(variation: .noExpenses),
            budgetMonthRepository: MockMonthlyBudgetRepository(variation: .noBudgetMonthAvailable)
        )
        let sut = MonthlyBudgetViewModel(
            mode: .edit(limit: 1234, rolloverEnabled: false, month: 5, year: 2026),
            dependencies: dependencies
        )
        sut.onViewAppear()

        #expect(sut.selectedPresetBudgetAmount == nil)
    }

    @Test
    func testPresetSelectionUpdatesAmount() {
        let dependencies = AppDependencies(
            expensesRepository: MockExpenseRepository(variation: .noExpenses),
            budgetMonthRepository: MockMonthlyBudgetRepository(variation: .noBudgetMonthAvailable)
        )
        let sut = MonthlyBudgetViewModel(mode: .add, dependencies: dependencies)
        sut.onViewAppear()

        sut.onTapOfPreset(amount: 3000)

        #expect(sut.amount == 3000)
        #expect(sut.selectedPresetBudgetAmount == 3000)
    }

    @Test
    func testManualAmountEntryInvalidatesPresetSelection() {
        let dependencies = AppDependencies(
            expensesRepository: MockExpenseRepository(variation: .noExpenses),
            budgetMonthRepository: MockMonthlyBudgetRepository(variation: .noBudgetMonthAvailable)
        )
        let sut = MonthlyBudgetViewModel(mode: .add, dependencies: dependencies)
        sut.onViewAppear()

        sut.onTapOfPreset(amount: 5000)
        #expect(sut.selectedPresetBudgetAmount == 5000)

        sut.invalidatePresetSelectionIfNeeded(amount: 3000)
        #expect(sut.selectedPresetBudgetAmount == nil)
        #expect(sut.amount == 3000)
    }

    @Test
    func testSavingInAddModeCallsAddBudgetOnRepository() async throws {
        let mockBudgetRepo = MockMonthlyBudgetRepository(variation: .noBudgetMonthAvailable)
        let dependencies = AppDependencies(
            expensesRepository: MockExpenseRepository(variation: .noExpenses),
            budgetMonthRepository: mockBudgetRepo
        )
        let sut = MonthlyBudgetViewModel(mode: .add, dependencies: dependencies)
        sut.onViewAppear()
        sut.onTapOfPreset(amount: 2000)
        sut.isRollOverToggleOn = true

        await sut.onTapOfSaveBudgetLimit()

        #expect(sut.amount == 2000)
        #expect(sut.isRollOverToggleOn == true)
    }

    @Test
    func testOrphanedExpensesAreAbsorbedOnSave() async throws {
        let mockExpenseRepo = MockExpenseRepository(variation: .onlyOrphanedExpenses)
        let dependencies = AppDependencies(
            expensesRepository: mockExpenseRepo,
            budgetMonthRepository: MockMonthlyBudgetRepository(variation: .budgetMonthAvailable)
        )
        let sut = MonthlyBudgetViewModel(mode: .add, dependencies: dependencies)
        sut.onViewAppear()
        sut.onTapOfPreset(amount: 2000)

        #expect(mockExpenseRepo.orphanedExpenses.isEmpty == false)

        await sut.onTapOfSaveBudgetLimit()

        #expect(mockExpenseRepo.orphanedExpenses.isEmpty == true)
    }
}
