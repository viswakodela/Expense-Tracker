//
//  AddExpenseBottomSheetViewModel.swift
//  HomeFeature
//
//  Created by Viswa Kodela on 2026-05-01.
//

import SwiftUI
import ExpenseTrackerCore
import MobileDesignSystem
import Utilities

// MARK: - ViewModel

@MainActor
@Observable
final class AddExpenseBottomSheetViewModel {

    // MARK: Amount
    var expenseAmount: Double?

    // MARK: Category
    var selectedCategory: ExpenseCategory?
    let categories: [ExpenseCategory] = ExpenseCategory.allCases

    // MARK: Merchant
    var merchantName: String = ""

    // MARK: Notes
    var notes: String = ""

    // MARK: Date
    var selectedDate: Date = .now
    var dayIntigerForIcon: Int { calendar.day(from: .now) }
    var isDatePickerPresented: Bool = false
    var dateRange: ClosedRange<Date> {
        if isRecurring {
            let today: Date = .now
            /// Latest date that the recurring expense will end is 5 years from today
            let nextFiveYearsRange: Date = calendar.date(byAdding: .year, value: 1, to: .now) ?? .now
            return today...nextFiveYearsRange
        } else {
            let startOfTheMonth: Date = calendar.startOfMonth(for: .now)
            return startOfTheMonth...Date()
        }
    }

    // MARK: Recurring
    var isRecurring: Bool = false
    var recurringFrequency: RecurringFrequency?
    var nextRecurringFrequencyDate: String? {
        recurringFrequency?.nextTransactionDate(from: selectedDate, dateConverter: dateConverter)
    }

    // MARK: Dismiss guard / warning
    var showUnsavedWarning: Bool = false

    // MARK: Computed

    var hasUnsavedChanges: Bool {
        (expenseAmount.map { $0 > 0 } ?? false)
        || !merchantName.isEmpty
        || !notes.isEmpty
        || selectedCategory != nil
        || isRecurring
    }

    var canSave: Bool {
        guard let amount = expenseAmount, amount > 0 else { return false }
        guard !merchantName.trimmingCharacters(in: .whitespaces).isEmpty else { return false }
        guard selectedCategory != nil else { return false }
        if isRecurring { return recurringFrequency != nil }
        return true
    }

    enum Field: Hashable {
        case amount
        case merchant
        case notes
    }

    var focusField: Field?
    var submitLabelOfKeyboard: SubmitLabel {
        guard let focusField else { return .next }
        switch focusField {
        case .amount where isRecurring || merchantName.isEmpty: return .continue
        case .merchant where isRecurring || notes.isEmpty || expenseAmount == nil: return .continue
        case .notes where isRecurring || expenseAmount == nil || merchantName.isEmpty: return .return
        case .amount: return .continue
        case .merchant: return .continue
        case .notes: return .done
        }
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
        if isRecurring, let recurringFrequency {
            pills.append(.init(
                label: "\(recurringFrequency.rawValue) · Recurring",
                color: ThemeProvider(.defaultTheme).colors.semanticColors.purple.color
            ))
        }
        return pills
    }

    // MARK: Injected
    private let calendar: Calendar
    private let currencyConverter: CurrencyConverter
    private let dateConverter: DateConverter
    private var dataDependencies: AppDataDependencies?

    init(
        currencyConverter: CurrencyConverter = .shared,
        dateConverter: DateConverter = .shared,
        calendar: Calendar = .current
    ) {
        self.currencyConverter = currencyConverter
        self.dateConverter = dateConverter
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
        withAnimation(.easeInOut(duration: 0.18)) {
            showUnsavedWarning = true
        }
        return false
    }

    /// Returns `true` on a successful save, `false` when validation fails.
    func onTapOfSaveExpense() async -> Bool {
        guard canSave, let expenseAmount, let selectedCategory else { return false }
        if isRecurring {
            return await saveAsRecurring(amount: expenseAmount, category: selectedCategory)
        } else {
            return await saveAsSingle(amount: expenseAmount, category: selectedCategory)
        }
    }

    private func saveAsRecurring(amount: Double, category: ExpenseCategory) async -> Bool {
        guard let frequency = recurringFrequency,
              let expensesRepo = dataDependencies?.expensesRepository else {
            return false
        }
        do {
            let expense = ExpenseDomain(
                amount: amount,
                date: selectedDate,
                category: category,
                merchantName: merchantName,
                notes: notes.isEmpty ? nil : notes,
                recurringFrequency: frequency,
                nextOccurrenceDate: frequency.nextDate(after: selectedDate),
                recurringIsActive: true
            )
            let month = calendar.month(from: selectedDate)
            let year = calendar.year(from: selectedDate)
            try await expensesRepo.addExpense(expense, month: month, year: year)
            return true
        } catch {
            print("Error saving recurring expense: \(error)")
            return false
        }
    }

    private func saveAsSingle(amount: Double, category: ExpenseCategory) async -> Bool {
        guard let expensesRepo = dataDependencies?.expensesRepository else { return false }
        do {
            let expense = ExpenseDomain(
                amount: amount,
                date: selectedDate,
                category: category,
                merchantName: merchantName,
                notes: notes.isEmpty ? nil : notes
            )
            let month = calendar.month(from: selectedDate)
            let year = calendar.year(from: selectedDate)
            try await expensesRepo.addExpense(expense, month: month, year: year)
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
        static let recurringSectionTitle: String = "RECURRING"
        static let recurringToggleLabel: String = "Recurring expense"
        static let recurringFrequencyLabel: String = "Repeats"
        static let nextTransactionLabel: String = "Next transaction"
    }

    struct SFSymbols {
        static let xmarkSymbol: String = "xmark.circle.fill"
        static let merchantSymbol: String = "storefront"
        static let notesSymbol: String = "list.bullet"
        static let recurringSymbol: String = "repeat"
        static func calendar(_ date: Int) -> String { "\(date).calendar" }
    }
}
