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
    var selectedPresetBudgetAmount: Double?
    var isToggleOn: Bool = false
    let presetBudgetAmounts: [Double] = [1_500, 2_000, 3_000, 5_000]

    init() {}
    
    // This will be triggered when a preset is selected
    func onTapOfPreset(amount: Double) {
        self.amount = amount
    }
    
    // This is used to invalidated the preset selection as soon as user started updating the amount in the TextField
    func invalidatePresetSelectionIfneeded(amount: Double) {
        if let selectedPresetBudgetAmount, amount != selectedPresetBudgetAmount {
            self.selectedPresetBudgetAmount = nil
        }
    }
    
    func onTapOfSaveBudgetLimit() {
        print("Save budget limit")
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
