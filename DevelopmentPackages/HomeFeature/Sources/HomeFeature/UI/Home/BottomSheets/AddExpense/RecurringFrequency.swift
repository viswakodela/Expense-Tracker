//
//  RecurringFrequency+CategoryItem.swift
//  HomeFeature
//
//  Created by Viswa Kodela on 2026-05-07.
//

import SwiftUI
import MobileDesignSystem
import Foundation
import Utilities

enum RecurringFrequency: String, CaseIterable, Identifiable, Hashable, Sendable {
    case daily = "Daily"
    case weekly = "Weekly"
    case biweekly = "Biweekly"
    case monthly = "Monthly"
    case yearly = "Yearly"

    var id: String { rawValue }
}

extension RecurringFrequency: CategoryItem {
    public var label: String { rawValue }

    public var emoji: String {
        switch self {
        case .daily: return "☀️"
        case .weekly: return "📅"
        case .biweekly: return "🗓️"
        case .monthly: return "🔄"
        case .yearly: return "🎯"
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
        let components: DateComponents
        switch self {
        case .daily: components = DateComponents(day: 1)
        case .weekly: components = DateComponents(day: 7)
        case .biweekly: components = DateComponents(day: 14)
        case .monthly: components = DateComponents(month: 1)
        case .yearly: components = DateComponents(year: 1)
        }
        if let date: Date = Calendar.current.date(byAdding: components, to: selectedDate) {
            return dateConverter.shortMonthDateYear(from: date)
        }
        return nil
    }
}
