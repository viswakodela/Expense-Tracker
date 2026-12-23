import SwiftUI
import MobileDesignSystem
import ExpenseTrackerCore
import Utilities

@MainActor
@Observable
final class SurfaceCardViewModel: Identifiable {

    enum Role {
        case budgetStatus
        case avgPerDay
    }

    private let role: Role
    private let currencyConverter: CurrencyConverter
    private let dateConverter: DateConverter
    private let calendar: Calendar

    private(set) var title: String = ""
    private(set) var content: String = ""
    private(set) var subtitle: String = ""
    private(set) var budgetStatus: BudgetStatus? = nil
    private(set) var hasExpenses: Bool = false
    private(set) var needsColorForAmountField: Bool = false
    private(set) var needsColorForSubtitleField: Bool = false

    init(role: Role, currencyConverter: CurrencyConverter = .shared, dateConverter: DateConverter, calendar: Calendar = .current) {
        self.role = role
        self.currencyConverter = currencyConverter
        self.dateConverter = dateConverter
        self.calendar = calendar
    }

    func update(with budgetMonth: BudgetMonthDomain?, orphanedExpenses: [ExpenseDomain]) {
        budgetStatus = budgetMonth?.budgetStatus
        hasExpenses = budgetMonth?.hasNoExpenses == false

        switch role {
        case .budgetStatus:
            updateBudgetStatus(from: budgetMonth, orphanedExpenses: orphanedExpenses)
        case .avgPerDay:
            updateAvgPerDay(from: budgetMonth, orphanedExpenses: orphanedExpenses)
        }
    }

    private func updateBudgetStatus(from budgetMonth: BudgetMonthDomain?, orphanedExpenses: [ExpenseDomain]) {
        if let budgetMonth {
            let bs = budgetMonth.budgetStatus
            title = bs == .overBudget ? LocalizedStrings.overByText : LocalizedStrings.remainingText
            content = bs == .overBudget
                ? currencyConverter.string(from: budgetMonth.overSpentAmount, maxFractionDigits: 0)
                : currencyConverter.string(from: budgetMonth.remaining, maxFractionDigits: 0)
            subtitle = !hasExpenses ? LocalizedStrings.fullBudgetText : bs.label
            needsColorForAmountField = bs != .onTrack
            needsColorForSubtitleField = true
        } else {
            title = LocalizedStrings.spentSoFarText
            content = currencyConverter.string(from: orphanedExpenses.reduce(0) { $0 + $1.amount })
            subtitle = LocalizedStrings.noLimitSetText
            needsColorForAmountField = false
            needsColorForSubtitleField = false
        }
    }

    private func updateAvgPerDay(from budgetMonth: BudgetMonthDomain?, orphanedExpenses: [ExpenseDomain]) {
        title = LocalizedStrings.avgPerDayText
        subtitle = "\(dateConverter.daysRemaining(in: .now)) \(LocalizedStrings.daysLeftText)"
        content = budgetMonth != nil
            ? currencyConverter.string(from: budgetMonth?.averagePerDay(dateConverter), maxFractionDigits: 0)
            : currencyConverter.string(from: orphanedExpenses.averagePerDay(dateConverter), maxFractionDigits: 0)
        needsColorForAmountField = false
        needsColorForSubtitleField = false
    }
}

private extension SurfaceCardViewModel {
    struct LocalizedStrings {
        static let spentSoFarText = "Spent so far"
        static let noLimitSetText = "No limit set"
        static let avgPerDayText = "Avg. per day"
        static let daysLeftText = "days left"
        static let remainingText = "Remaining"
        static let overByText = "Over by"
        static let fullBudgetText = "Full budget"
    }
}
