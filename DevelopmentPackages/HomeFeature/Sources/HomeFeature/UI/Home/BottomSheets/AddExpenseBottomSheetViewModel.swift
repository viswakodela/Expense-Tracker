//
//  AddExpenseBottomSheetViewModel.swift
//  HomeFeature
//
//  Created by Viswa Kodela on 2026-05-01.
//

import SwiftUI
import ExpenseTrackerCore

@MainActor
@Observable
final class AddExpenseBottomSheetViewModel {
    // Primary TextField related
    var expenseAmount: Double?

    // Category Section related
    let categories: [ExpenseCategory] = ExpenseCategory.allCases
    var selectedCategory: ExpenseCategory?

    // Marchant Data
    var merchantName: String = ""

    // Notes related
    var notes: String = ""
    var notesPlaceholder: String = LocalizedString.notesTextViewPlaceholder

    // Date picker related
    var selectedDate: Date = .now
    var dayIntigerForIcon: Int {
        calendar.day(from: .now)
    }
    var isDatePickerPresented: Bool = false

    var canDismissSheet: Bool {
        (expenseAmount != nil && selectedCategory != nil)
    }

    // MARK: Injected
    private let calendar: Calendar
    private var dataDependencies: AppDataDependencies?

    init(calendar: Calendar = .current) {
        self.calendar = calendar
    }

    func injectDataDependencies(_ dependencies: AppDataDependencies?) {
        self.dataDependencies = dependencies
    }

    func onTapOfSaveExpense() async {
        guard let expenseAmount,
              let selectedCategory,
              let expensesRepository = dataDependencies?.expensesRepository else {
            return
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
        } catch {
            print("Error while saving expense: \(error)")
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
        static let notesTextViewPlaceholder: String = "Add a note (optional)"
        static let saveExpensesButtonText: String = "Save expense"
    }

    struct SFSymbols {
        static let xmarkSymbol: String = "xmark"
        static let notesSymbol: String = "list.bullet"
        static func calendar(_ date: Int) -> String {
            "\(date).calendar"
        }
    }
}
