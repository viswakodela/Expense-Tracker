//
//  MonthlyBudgetViewModel.swift
//  HomeFeature
//
//  Created by Viswa Kodela on 2026-04-27.
//

import SwiftUI
import ExpenseTrackerCore

@MainActor
@Observable
final class MonthlyBudgetViewModel {

    private(set) var savedMonthlyBudget: BudgetMonthDomain?
    var amount: Double?
    var selectedPresetBudgetAmount: Double?
    var isRollOverToggleOn: Bool = false
    let presetBudgetAmounts: [Double] = [1_500, 2_000, 3_000, 5_000]
    private var isUserUpdatingBudget: Bool = false

    private let expensesRepository: any ExpenseRepositoryType
    private let budgetMonthRepository: any BudgetMonthRepositoryType
    private let calendar: Calendar

    init(
        calendar: Calendar = .current,
        budgetDomain: BudgetMonthDomain?,
        dependencies: AppDataDependencies = .shared
    ) {
        self.calendar = calendar
        self.savedMonthlyBudget = budgetDomain
        self.expensesRepository = dependencies.expensesRepository
        self.budgetMonthRepository = dependencies.budgetMonthRepository
    }

    func onViewAppear() {
        updateMonthlyBudgetIfNeeded()
    }

    private func updateMonthlyBudgetIfNeeded() {
        if let savedMonthlyBudget {
            isUserUpdatingBudget = true
            amount = savedMonthlyBudget.limit
            isRollOverToggleOn = savedMonthlyBudget.rolloverEnabled
        }
    }

    // This will be triggered when a preset is selected
    func onTapOfPreset(amount: Double) {
        self.selectedPresetBudgetAmount = amount
        self.amount = amount
    }
    
    // This is used to invalidated the preset selection as soon as user started updating the amount in the TextField
    func invalidatePresetSelectionIfNeeded(amount: Double) {
        if let selectedPresetBudgetAmount, amount != selectedPresetBudgetAmount {
            self.selectedPresetBudgetAmount = nil
            self.amount = amount
        }
    }
    
    func onTapOfSaveBudgetLimit() async {
        guard let amount else {
            return
        }

        do {
            let now: Date = .now
            let month: Int = calendar.component(.month, from: now)
            let year: Int = calendar.component(.year, from: now)
            let existingExpenses: [ExpenseDomain] = self.savedMonthlyBudget?.expenses ?? []
            let orphanedExpenses: [ExpenseDomain] = await checkAnyOrphanedExpensesAvailable()
            if !orphanedExpenses.isEmpty {
                await deleteOrphanedExpenses(expenses: orphanedExpenses)
            }
            let budgetMonthDomain: BudgetMonthDomain = .init(
                month: month,
                year: year,
                limit: amount,
                rolloverEnabled: isRollOverToggleOn,
                expenses: existingExpenses + orphanedExpenses
            )
            if isUserUpdatingBudget {
                try await budgetMonthRepository.updateBudgetMonth(with: budgetMonthDomain)
            } else {
                self.savedMonthlyBudget = try await budgetMonthRepository.addBudgetMonth(budgetMonthDomain)
            }
        } catch {
            print(error)
        }
    }

    private func checkAnyOrphanedExpensesAvailable() async -> [ExpenseDomain] {
        let date: Date = .now
        let startDate = calendar.startOfMonth(for: date)
        let endDate = calendar.endOfMonth(for: date)
        do {
            return try await expensesRepository.fetchOrphanedExpenses(between: startDate, and: endDate, sortOption: .dateDescending, fetchLimit: .max)
        } catch {
            print("Error fetching Orphaned expanses: \(error)")
            return []
        }
    }

    private func deleteOrphanedExpenses(expenses: [ExpenseDomain]) async {
        do {
            try await expensesRepository.deleteAllOrphanedExpenses(expenses)
        } catch {
            print("Failed deleting orphaned expenses: \(error)")
        }
    }

    func onTapOfRemoveBudgetLimit() {
        print("Remove budget limit")
    }
}

// MARK: Localized String
extension MonthlyBudgetViewModel {
    enum LocalizedStrings {
        static let screenTitle: String = "Monthly Budget"
        static let screenSubtitle: String = "Set how much you want to spend each month. We'll track your progress and alert you as you approach your limit."
        static let textFieldPlaceholder: String = "$3,000"
        static let infoText: String = "Budget amount"
        static let helperText: String = "Tap to edit · Use keyboard to type amount"
        static let quickPresetsText: String = "QUICK PRESETS"
        static let optionsText: String = "OPTIONS"
        static let unusedBudgetTitle: String = "Roll over unused budget"
        static let unusedBudgetHelperText: String = "Carry leftover to next month"
        static let saveBudgetLimitString: String = "Save budget"
        static let removeBudgetLimitString: String = "Remove budget limit"
    }
}
