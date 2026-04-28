//
//  MonthlyBudgetViewModel.swift
//  HomeFeature
//
//  Created by Viswa Kodela on 2026-04-27.
//

import SwiftUI

@MainActor
@Observable
final class MonthlyBudgetViewModel {
    
    var amount: Double?

    init() {}
}

// MARK: Localized String
extension MonthlyBudgetViewModel {
    enum LocalizedStrings {
        static let screenTitle: String = "Monthly Budget"
        static let screenSubtitle: String = "Set how much you want to spend each month. We'll track your progress and alert you as you approach your limit."
        static let textFieldPlaceholder: String = "$3,000"
        static let infoText: String = "Budget amount"
        static let helperText: String = "Tap to edit · Use keyboard to type amount"
    }
}
