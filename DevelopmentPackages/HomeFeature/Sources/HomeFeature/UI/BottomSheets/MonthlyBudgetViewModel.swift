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
    
    let screenTitle: String = "Monthly Budget"
    let screenSubtitle: String = "Set how much you want to spend each month. We'll track your progress and alert you as you approach your limit."
    let textFieldPlaceholder: String = "$3,000"
    let infoText: String = "Budget amount"
    let helperText: String = "Tap to edit · Use keyboard to type amount"
    
    init() {}
}
