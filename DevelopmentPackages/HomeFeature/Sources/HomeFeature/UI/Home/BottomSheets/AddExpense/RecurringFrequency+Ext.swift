//
//  RecurringFrequency+CategoryItem.swift
//  HomeFeature
//
//  Created by Viswa Kodela on 2026-05-07.
//

import SwiftUI
import MobileDesignSystem
import Utilities
import ExpenseTrackerCore

extension RecurringFrequency: CategoryItem {
    public var label: String { rawValue }

    public var emoji: String {
        switch self {
        case .daily:     return "☀️"
        case .weekly:    return "📅"
        case .biweekly:  return "🗓️"
        case .monthly:   return "🔄"
        case .yearly:    return "🎯"
        }
    }

    public var accentColor: Color {
        ThemeProvider(.defaultTheme).colors.brandColors.active.color
    }

    public var backgroundColor: Color {
        ThemeProvider(.defaultTheme).colors.backgroundColors.primaryTint.color
    }

    public var unselectedBackgroundColor: Color {
        ThemeProvider(.defaultTheme).colors.backgroundColors.secondary.color
    }

    func nextTransactionDate(from selectedDate: Date, dateConverter: DateConverter) -> String? {
        dateConverter.shortMonthDateYear(from: nextDate(after: selectedDate))
    }
}
