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
    var expenseAmount: Double?
    var categories: [ExpenseCategory] = ExpenseCategory.allCases
    var selectedCategory: ExpenseCategory?
    var notes: String = ""
    var notesPlaceholder: String = LocalizedString.notesTextViewPlaceholder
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

extension ExpenseCategory: @retroactive CategoryItem {

    public var label: String {
        self.rawValue
    }

    public var emoji: String {
        switch self {
        case .food: return "🥗"
        case .transport: return "🚌"
        case .health: return "🩺"
        case .entertainment: return "🎬"
        case .housing: return "🏡"
        case .other: return "🤔"
        }
    }

    public var accentColor: Color {
        switch self {
        case .food:
            ThemeProvider(.defaultTheme).colors.categoryColors.foodIcon.color
        case .transport:
            ThemeProvider(.defaultTheme).colors.categoryColors.transportIcon.color
        case .health:
            ThemeProvider(.defaultTheme).colors.categoryColors.healthIcon.color
        case .entertainment:
            ThemeProvider(.defaultTheme).colors.categoryColors.entertainmentIcon.color
        case .housing:
            ThemeProvider(.defaultTheme).colors.categoryColors.housingIcon.color
        case .other:
            ThemeProvider(.defaultTheme).colors.categoryColors.otherIcon.color
        }
    }

    public var backgroundColor: Color {
        switch self {
        case .food:
            ThemeProvider(.defaultTheme).colors.categoryColors.foodBackground.color
        case .transport:
            ThemeProvider(.defaultTheme).colors.categoryColors.transportBackground.color
        case .health:
            ThemeProvider(.defaultTheme).colors.categoryColors.healthBackground.color
        case .entertainment:
            ThemeProvider(.defaultTheme).colors.categoryColors.entertainmentBackground.color
        case .housing:
            ThemeProvider(.defaultTheme).colors.categoryColors.housingBackground.color
        case .other:
            ThemeProvider(.defaultTheme).colors.categoryColors.otherBackground.color
        }
    }

    public var unselectedBackgroundColor: Color {
        ThemeProvider(.defaultTheme).colors.backgroundColors.primary.color
    }
}
