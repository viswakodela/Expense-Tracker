//
//  AddExpenseBottomSheetViewModel.swift
//  HomeFeature
//
//  Created by Viswa Kodela on 2026-05-01.
//

import SwiftUI

@MainActor
@Observable
final class AddExpenseBottomSheetViewModel {
    var expenseAmount: Double?
}

extension AddExpenseBottomSheetViewModel {
    struct LocalizedString {
        static let sheetTitle: String = "Add expense"
        static let textFieldInfoText: String = "Amount"
        static let expenseTextFieldPlaceholder: String = "$38.00"
        static let categorySectionTitle: String = "CATEGORY"
        static let detailsSectionTitle: String = "DETAILS"
        static let notesTextViewPlaceholder: String = "Add a note (optional)"
        static let saveNotesButtonText: String = "Save expense"
    }

    struct SFSymbols {
        static let xmarkSymbol: String = "xmark"
        static let notesSymbol: String = "list.bullet"
        static func calendar(_ date: Int) -> String {
            "\(date).calendar"
        }
    }
}
