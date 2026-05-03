//
//  HeroBudgetModel.swift
//  HomeFeature
//
//  Created by Viswa Kodela on 2026-04-30.
//

import Foundation
import ExpenseTrackerCore
import MobileDesignSystem
import SwiftUI

struct HeroBudgetModel: Identifiable, Sendable, Equatable {
    let id: UUID
    let overallLimit: String
    let cardTitle: String
    let progressBarValue: Float
    let percentageUsedText: String
    let remainingAmountText: String
    let totalSpent: String
    let progressBarColor: Color
    let rollOverStatus: RollOverBudgetStatus

    var usedAmountOutOfAvailable: String {
        return "\(totalSpent) of \(overallLimit)"
    }

    init(
        id: UUID = .init(),
        overallLimit: String,
        cardTitle: String,
        percentageValue: Float,
        percentageUsedText: String,
        remainingAmountText: String,
        totalSpent: String,
        progressBarColor: Color,
        rollOverStatus: RollOverBudgetStatus
    ) {
        self.id = id
        self.overallLimit = overallLimit
        self.cardTitle = cardTitle
        self.progressBarValue = percentageValue
        self.percentageUsedText = percentageUsedText
        self.remainingAmountText = remainingAmountText
        self.totalSpent = totalSpent
        self.progressBarColor = progressBarColor
        self.rollOverStatus = rollOverStatus
    }
}
