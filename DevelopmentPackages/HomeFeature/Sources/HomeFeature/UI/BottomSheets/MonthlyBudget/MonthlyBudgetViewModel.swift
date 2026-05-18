//
//  MonthlyBudgetViewModel.swift
//  HomeFeature
//
//  Created by Viswa Kodela on 2026-04-27.
//

import SwiftUI
import ExpenseTrackerCore
import MobileDesignSystem
import Utilities

@MainActor
@Observable
final class MonthlyBudgetViewModel {

    // MARK: - Mode

    enum Mode {
        case add
        case edit(limit: Double, rolloverEnabled: Bool, month: Int, year: Int)
    }

    // MARK: - State

    var amount: Double?
    var selectedPresetBudgetAmount: Double?
    var isRollOverToggleOn: Bool = false
    var showUnsavedWarning: Bool = false
    let presetBudgetAmounts: [Double] = [1_500, 2_000, 3_000, 5_000]

    var hasUnsavedChanges: Bool {
        switch mode {
        case .add:
            return (amount ?? 0) > 0 || isRollOverToggleOn
        case .edit(let originalLimit, let originalRollover, _, _):
            return amount != originalLimit || isRollOverToggleOn != originalRollover
        }
    }

    var canSave: Bool {
        switch mode {
        case .add:
            return (amount ?? 0) > 0
        case .edit(limit: let originalLimit, rolloverEnabled: let originalRollover, month: _, year: _):
            return amount != originalLimit || isRollOverToggleOn != originalRollover
        }
    }

    var unsavedPills: [UnsavedPill] {
        var pills: [UnsavedPill] = []
        guard let amount, amount > 0 else {
            return pills
        }
        if case .edit(let limit, let originalRollover, let month, let year) = mode {
            if self.amount != limit {
                pills.append(
                    .init(
                        label: currencyConverter.string(from: amount, maxFractionDigits: 0),
                        color: ThemeProvider(.defaultTheme).colors.semanticColors.purple.color
                    )
                )
            }
            if isRollOverToggleOn != originalRollover {
                pills.append(
                    .init(
                        label: "Rollover changed",
                        color: ThemeProvider(.defaultTheme).colors.brandColors.active.color
                    )
                )
            }
        }
        return pills
    }

    // MARK: - Injected

    private let mode: Mode
    private let currencyConverter: CurrencyConverter
    private let expensesRepository: any ExpenseRepositoryType
    private let budgetMonthRepository: any BudgetMonthRepositoryType
    private let dateConverter: DateConverter

    init(
        mode: Mode,
        dateConverter: DateConverter = .shared,
        currencyConverter: CurrencyConverter = .shared,
        dependencies: AppDependencies = .shared
    ) {
        self.mode = mode
        self.dateConverter = dateConverter
        self.currencyConverter = currencyConverter
        self.expensesRepository = dependencies.expensesRepository
        self.budgetMonthRepository = dependencies.budgetMonthRepository
    }

    func onViewAppear() {
        if case .edit(let limit, let rolloverEnabled, _, _) = mode {
            amount = limit
            isRollOverToggleOn = rolloverEnabled
            selectedPresetBudgetAmount = presetBudgetAmounts.contains(limit) ? limit : nil
        }
    }

    // MARK: - Actions

    /// Returns `true` when the sheet can be dismissed immediately (no unsaved changes).
    /// Returns `false` and shows the unsaved-changes banner when there are pending edits.
    @discardableResult
    func handleDismissAttempt() -> Bool {
        guard hasUnsavedChanges else { return true }
        withAnimation(.easeInOut(duration: 0.18)) {
            showUnsavedWarning = true
        }
        return false
    }

    func onTapOfPreset(amount: Double) {
        self.selectedPresetBudgetAmount = amount
        self.amount = amount
    }

    func invalidatePresetSelectionIfNeeded(amount: Double) {
        if let selectedPresetBudgetAmount, amount != selectedPresetBudgetAmount {
            self.selectedPresetBudgetAmount = nil
            self.amount = amount
        }
    }

    @discardableResult
    func onTapOfSaveBudgetLimit() async -> Bool {
        guard canSave, let amount else {
            return false
        }

        do {
            let orphanedExpenses = await fetchOrphanedExpenses()
            if !orphanedExpenses.isEmpty {
                await deleteOrphanedExpenses(orphanedExpenses)
            }

            switch mode {
            case .add:
                let month = dateConverter.month(from: .now)
                let year = dateConverter.year(from: .now)
                let domain = BudgetMonthDomain(
                    month: month,
                    year: year,
                    limit: amount,
                    rolloverEnabled: isRollOverToggleOn,
                    expenses: orphanedExpenses
                )
                try await budgetMonthRepository.addBudgetMonth(domain)
                return true
            case .edit(_, _, let month, let year):
                let existingExpenses = (try? await budgetMonthRepository.fetchBudgetFor(month: month, year: year))?.expenses ?? []
                let domain = BudgetMonthDomain(
                    month: month,
                    year: year,
                    limit: amount,
                    rolloverEnabled: isRollOverToggleOn,
                    expenses: existingExpenses + orphanedExpenses
                )
                try await budgetMonthRepository.updateBudgetMonth(with: domain)
                return true
            }
        } catch {
            print(error)
            return false
        }
    }

    func onTapOfRemoveBudgetLimit() {
        print("Remove budget limit")
    }
}

// MARK: - Private helpers

private extension MonthlyBudgetViewModel {

    func fetchOrphanedExpenses() async -> [ExpenseDomain] {
        let date: Date = .now
        let startDate = dateConverter.startOfMonth(for: date)
        let endDate = dateConverter.endOfMonth(for: date)
        do {
            return try await expensesRepository.fetchOrphanedExpenses(
                between: startDate,
                and: endDate,
                sortOption: .dateDescending,
                fetchLimit: .max
            )
        } catch {
            print("Error fetching orphaned expenses: \(error)")
            return []
        }
    }

    func deleteOrphanedExpenses(_ expenses: [ExpenseDomain]) async {
        do {
            try await expensesRepository.deleteAllOrphanedExpenses(expenses)
        } catch {
            print("Failed deleting orphaned expenses: \(error)")
        }
    }
}

// MARK: - Localized Strings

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
