//
//  AddExpenseBottomSheetViewModel.swift
//  HomeFeature
//
//  Created by Viswa Kodela on 2026-05-01.
//

import SwiftUI
import ExpenseTrackerCore
import MobileDesignSystem

@MainActor
@Observable
final class AddExpenseBottomSheetViewModel {

    // MARK: Amount
    var expenseAmount: Double?

    // MARK: Category
    let categories: [ExpenseCategory] = ExpenseCategory.allCases
    var selectedCategory: ExpenseCategory?

    // MARK: Merchant
    var merchantName: String = ""
    var merchantNameTouched: Bool = false

    // MARK: Notes
    var notes: String = ""
    var notesPlaceholder: String = LocalizedString.notesTextViewPlaceholder

    // MARK: Date
    var selectedDate: Date = .now
    var dayIntigerForIcon: Int { calendar.day(from: .now) }
    var isDatePickerPresented: Bool = false

    // MARK: Dismiss guard / warning
    var showUnsavedWarning: Bool = false
    var bounceOffset: CGFloat = 0

    // MARK: Computed

    var hasUnsavedChanges: Bool {
        (expenseAmount.map { $0 > 0 } ?? false)
        || !merchantName.isEmpty
        || !notes.isEmpty
        || selectedCategory != nil
    }

    var canSave: Bool {
        guard let amount = expenseAmount, amount > 0 else { return false }
        return !merchantName.trimmingCharacters(in: .whitespaces).isEmpty
    }

    var unsavedPills: [UnsavedPill] {
        var pills: [UnsavedPill] = []
        if let amount = expenseAmount, amount > 0 {
            pills.append(.init(
                label: currencyConverter.string(from: amount),
                color: ThemeProvider(.defaultTheme).colors.brandColors.active.color
            ))
        }
        if let category = selectedCategory {
            pills.append(.init(label: category.rawValue, color: category.accentColor))
        }
        if !merchantName.isEmpty {
            pills.append(.init(
                label: merchantName,
                color: ThemeProvider(.defaultTheme).colors.semanticColors.success.color
            ))
        }
        return pills
    }

    // MARK: Injected
    private let calendar: Calendar
    private let currencyConverter: CurrencyConverter
    private var dataDependencies: AppDataDependencies?

    init(currencyConverter: CurrencyConverter = .shared, calendar: Calendar = .current) {
        self.currencyConverter = currencyConverter
        self.calendar = calendar
    }

    func injectDataDependencies(_ dependencies: AppDataDependencies?) {
        self.dataDependencies = dependencies
    }

    // MARK: Actions

    /// Returns `true` when the sheet can be dismissed immediately (no unsaved data).
    /// Returns `false` and triggers the bounce + warning banner when there are unsaved changes.
    @discardableResult
    func handleDismissAttempt() -> Bool {
        guard hasUnsavedChanges else {
            return true
        }
        withAnimation(.easeOut(duration: 0.22)) {
            showUnsavedWarning = true
        }
        return false
    }

    /// Returns `true` on a successful save, `false` when validation fails.
    func onTapOfSaveExpense() async -> Bool {
        merchantNameTouched = true

        guard canSave,
              let expenseAmount,
              let selectedCategory,
              let expensesRepository = dataDependencies?.expensesRepository else {
            withAnimation(.spring(response: 0.35, dampingFraction: 0.5)) {
                bounceOffset = 8
            }
            Task {
                try? await Task.sleep(for: .milliseconds(120))
                withAnimation(.spring(response: 0.35, dampingFraction: 0.5)) {
                    bounceOffset = 0
                }
            }
            return false
        }
        do {
            let expenseDomain: ExpenseDomain = .init(
                amount: expenseAmount,
                date: selectedDate,
                category: selectedCategory,
                merchantName: merchantName,
                notes: notes.isEmpty ? nil : notes
            )
            let month: Int = calendar.month(from: selectedDate)
            let year: Int = calendar.year(from: selectedDate)
            try await expensesRepository.addExpense(expenseDomain, month: month, year: year)
            return true
        } catch {
            print("Error while saving expense: \(error)")
            return false
        }
    }
}

extension AddExpenseBottomSheetViewModel {
    struct LocalizedString {
        static let sheetTitle: String = "Add expense"
        static let textFieldInfoText: String = "Amount"
        static let expenseTextFieldPlaceholder: String = "$38.00"
        static let categorySectionTitle: String = "CATEGORY"
        static let detailsSectionTitle: String = "DETAILS"
        static let merchantNamePlaceholder: String = "Merchant name"
        static let notesTextViewPlaceholder: String = "Add a note (optional)"
        static let saveExpensesButtonText: String = "Save expense"
        static let requiredLabel: String = "Required"
        static let unsavedWarningTitle: String = "Leave without saving?"
        static let unsavedWarningSubtitle: String = "These entries will be lost"
        static let discardLabel: String = "Discard"
        static let keepEditingLabel: String = "Keep editing"
    }

    struct SFSymbols {
        static let xmarkSymbol: String = "xmark.circle.fill"
        static let merchantSymbol: String = "storefront"
        static let notesSymbol: String = "list.bullet"
        static func calendar(_ date: Int) -> String { "\(date).calendar" }
    }
}
