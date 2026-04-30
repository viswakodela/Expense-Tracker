//
//  MonthlyBudgetViewModel.swift
//  HomeFeature
//
//  Created by Viswa Kodela on 2026-04-27.
//

import SwiftUI
import ExpenseTrackerCore

@MainActor
@Observable
final class MonthlyBudgetViewModel {
    
    var amount: Double?
    var selectedPresetBudgetAmount: Double?
    var isToggleOn: Bool = false
    let presetBudgetAmounts: [Double] = [1_500, 2_000, 3_000, 5_000]

    private var dataDependencies: AppDataDependencies?
    private let calendar: Calendar

    init(calendar: Calendar = .current) {
        self.calendar = calendar
    }

    func initializeDependencies(_ dataDependencies: AppDataDependencies?) {
        self.dataDependencies = dataDependencies
    }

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
    
    func onTapOfSaveBudgetLimit() async {
//        guard let amount else {
//            return
//        }
//
//        do {
//            let budgetMonthRecord = try await budgetMonthRepository.fetchOrCreate(month: calendar.month(from: .now), year: calendar.year(from: .now))
//            try await budgetMonthRepository.updateLimit(amount, month: calendar.month(from: .now), year: calendar.year(from: .now))
//        } catch {
//            print(error)
//        }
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
