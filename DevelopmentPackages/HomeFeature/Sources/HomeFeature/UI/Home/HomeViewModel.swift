//
//  HomeViewModel.swift
//  HomeFeature
//
//  Created by Viswa Kodela on 2026-04-26.
//

import SwiftUI
import ExpenseTrackerCore
import MobileDesignSystem
import Utilities

@MainActor
@Observable
final class HomeViewModel {
    // MARK: Observables
    var isBottomSheetPresented: Bool = false
    var bottomViewType: HomeViewBottomSheetType = .none
    private var budgetMonthDomain: BudgetMonthDomain?
    private(set) var heroCardModel: HeroCardModel?
    private(set) var cardInfoModels: [CardInfoModel] = []

    // MARK: Injected
    private var dataDependency: AppDataDependencies?
    let currencyConverter: CurrencyConverter
    private let numericConverter: NumericConverter
    private let calendar: Calendar

    init(currencyConverter: CurrencyConverter = .shared, numericConverter: NumericConverter = .default, calendar: Calendar = .current) {
        self.currencyConverter = currencyConverter
        self.numericConverter = numericConverter
        self.calendar = calendar
    }

    /// Injects the data layer dependencies required for repository access.
    func initializeDependencies(_ dataDependency: AppDataDependencies?) {
        self.dataDependency = dataDependency
    }

    /// Called when the home view appears; triggers an initial budget fetch for the current month.
    func onViewAppear() async {
        await fetchBudgetMonth()
        let orphanedExpenses: [ExpenseDomain] = await fetchOrphanedExpenses()
        self.cardInfoModels = createCardInfoModels(from: budgetMonthDomain, orphanedExpenses: orphanedExpenses)
    }

    /// Updates the hero card when an external budget change is observed (e.g. after setting a new limit).
    func updateBudgetMonth(with data: BudgetMonthDomain) async {
        self.heroCardModel = createHeroCardModel(from: data)
    }

    /// Presents the monthly budget bottom sheet.
    func onTapOfSetBudget() {
        isBottomSheetPresented = true
        bottomViewType = .monthlyBudget(budget: budgetMonthDomain)
    }

    func onTapOfUpdateBudget() {
        if let budgetMonthDomain {
            isBottomSheetPresented = true
            bottomViewType = .monthlyBudget(budget: budgetMonthDomain)
        }
    }

    /// Presents the add expense bottom sheet.
    func onTapOfAddNewExpense() {
        isBottomSheetPresented = true
        bottomViewType = .addExpense
    }

    /// Dismisses any active bottom sheet and resets its type.
    func dismissBottomSheet(withRefresh shouldRefresh: Bool = true) async {
        if shouldRefresh {
            await refreshHomePage()
        }

        isBottomSheetPresented = false
        bottomViewType = .none
    }
}

// MARK: Private
private extension HomeViewModel {
    func refreshHomePage() async {
        await onViewAppear()
    }
    /// Fetches the budget record for the current month/year and populates `heroBudgetModel`.
    func fetchBudgetMonth() async {
        guard let budgetMonthRepository = dataDependency?.budgetMonthRepository else {
            return
        }

        do {
            let month: Int = calendar.month(from: .now)
            let year: Int = calendar.year(from: .now)
            self.budgetMonthDomain = try await budgetMonthRepository.fetchBudgetFor(month: month, year: year)
            self.heroCardModel = createHeroCardModel(from: budgetMonthDomain)
//            #if DEBUG
//            self.budgetMonthDomain = .createMockBudgetMonth(month: 4, year: 2026, limit: 2000, rolloverEnabled: true, rolloverAmount: 0, expenses: .overBudgetMockExpenses)
//            self.heroBudgetModel = createHeroBudgetModel(from: budgetMonthDomain)
//            #else
//            self.budgetMonthDomain = try await budgetMonthRepository.fetchBudgetFor(month: month, year: year)
//            self.heroBudgetModel = createHeroBudgetModel(from: budgetMonthDomain)
//            #endif
        } catch {
            print("HomeView Failed with Error 🚨, \(error)")
        }
    }

    func fetchOrphanedExpenses() async -> [ExpenseDomain] {
        guard let expensesRepository = dataDependency?.expensesRepository else {
            return []
        }

        let date: Date = .now
        let startDate = calendar.startOfMonth(for: date)
        let endDate = calendar.endOfMonth(for: date)
        do {
            return try await expensesRepository.fetchOrphanedExpenses(between: startDate, and: endDate)
        } catch {
            print("Error fetching orphaned models: \(error)")
            return []
        }
    }

    /// Converts a `BudgetMonthDomain` into a display-ready `HeroBudgetModel`, formatting
    /// currency strings and mapping budget status to a progress bar color.
    private func createHeroCardModel(from budget: BudgetMonthDomain?) -> HeroCardModel? {
        guard let budget else {
            return nil
        }
        let dollarAmount: String = currencyConverter.string(from: budget.limit, minFractionDigits: 0)
        let roundedPercentageValue: String = numericConverter.string(from: (budget.percentageUsed) * 100, minDecimalPlaces: .zero, maxDecimalPlaces: .zero)
        let percentageUsed: String = "\(roundedPercentageValue) %"
        let totalSpent: String = currencyConverter.string(from: budget.totalSpent, minFractionDigits: 0)
        let remainingBudget: String = remainingAmountText()

        var progressBarColor: Color {
            switch budget.budgetStatus {
            case .overBudget:
                return ThemeProvider(.defaultTheme).colors.semanticColors.danger.color
            case .onTrack:
                return ThemeProvider(.defaultTheme).colors.semanticColors.success.color
            case .nearLimit:
                return ThemeProvider(.defaultTheme).colors.semanticColors.warning.color
            }
        }

        return .init(
            overallLimit: dollarAmount,
            cardTitle: LocalizedStrings.monthlyBudgetCardTitle,
            percentageValue: Float(min(1, budget.percentageUsed)), // min is used to limit the warning we get on ProgressView.
            percentageUsedText: percentageUsed,
            remainingAmountText: remainingBudget,
            totalSpent: totalSpent,
            progressBarColor: progressBarColor,
            rollOverStatus: budget.rollOverBudgetStatus
        )
    }

    private func createCardInfoModels(from budgetMonth: BudgetMonthDomain?, orphanedExpenses: [ExpenseDomain]) -> [CardInfoModel] {
        var cardInfoModels: [CardInfoModel] = []
        if let budgetMonth {
            let spentAmountTitle: String = budgetStatus == .overBudget ? LocalizedStrings.overByText : LocalizedStrings.remainingText
            let spentAmountLabel: String = budgetStatus == .overBudget ? overSpentAmountText(maxFractionDigits: 0) : remainingAmountText()
            let spentAmountSubtitle: String = !hasExpenses ? LocalizedStrings.fullBudgetText : budgetMonth.budgetStatus.label

            cardInfoModels.append(
                .init(
                    title: spentAmountTitle,
                    content: spentAmountLabel,
                    subtitle: spentAmountSubtitle,
                    needsColorForAmountField: needsColorForAmountField,
                    needsColorForSubtitleField: needsColorForSubtitle
                )
            )

            let avgPerDayAmountLabel: String = currencyConverter.string(from: budgetMonth.averagePerDay, maxFractionDigits: 0)
            let remainingDaysLeft: String = "\(calendar.daysRemaining(in: .now)) \(LocalizedStrings.daysLeftText)"
            cardInfoModels.append(.init(title: LocalizedStrings.avgPerDayText, content: avgPerDayAmountLabel, subtitle: remainingDaysLeft))
        } else {

            let orphanedExpenseAmount: Double = orphanedExpenses.reduce(0) { $0 + $1.amount }
            let amountValue: String = currencyConverter.string(from: orphanedExpenseAmount)
            cardInfoModels.append(.init(title: LocalizedStrings.spentSoFarText, content: amountValue, subtitle: LocalizedStrings.noLimitSetText))

            let avgPerDayAmountLabel: String = currencyConverter.string(from: orphanedExpenses.averagePerDay, maxFractionDigits: 0)
            let remainingDaysLeft: String = "\(calendar.daysRemaining(in: .now)) \(LocalizedStrings.daysLeftText)"
            cardInfoModels.append(.init(title: LocalizedStrings.avgPerDayText, content: avgPerDayAmountLabel, subtitle: remainingDaysLeft))
        }
        return cardInfoModels
    }
}

extension HomeViewModel {
    struct CardInfoModel: Identifiable, Hashable, Equatable {
        let id: UUID
        let title: String
        let content: String
        let subtitle: String
        let needsColorForAmountField: Bool
        let needsColorForSubtitleField: Bool

        init(
            id: UUID = .init(),
            title: String,
            content: String,
            subtitle: String,
            needsColorForAmountField: Bool = false,
            needsColorForSubtitleField: Bool = false
        ) {
            self.id = id
            self.title = title
            self.content = content
            self.subtitle = subtitle
            self.needsColorForAmountField = needsColorForAmountField
            self.needsColorForSubtitleField = needsColorForSubtitleField
        }
    }

    var budgetStatus: BudgetStatus? {
        budgetMonthDomain?.budgetStatus
    }

    var budgetStatusCardTitle: String {
        switch budgetStatus {
        case .onTrack, .nearLimit: LocalizedStrings.remainingText
        case .overBudget: LocalizedStrings.overByText
        default: ""
        }
    }

    var needsColorForAmountField: Bool {
        guard let budgetStatus, budgetMonthDomain != nil else {
            return false
        }
        switch budgetStatus {
        case .onTrack: return false
        case .nearLimit, .overBudget: return true
        }
    }

    var needsColorForSubtitle: Bool {
        budgetMonthDomain != nil ? true : false
    }

    var hasMonthlyBudgetToPresent: Bool {
        budgetMonthDomain?.limit != nil
    }

    var hasExpenses: Bool {
        budgetMonthDomain?.hasNoExpenses == false
    }

    func overSpentAmountText(maxFractionDigits: Int = 0) -> String {
        if let amount = budgetMonthDomain?.overSpentAmount {
            return currencyConverter.string(from: amount, maxFractionDigits: maxFractionDigits)
        }
        return ""
    }

    func remainingAmountText(maxFractionDigits: Int = 0) -> String {
        if let amount = budgetMonthDomain?.remaining, amount >= 0 {
            return currencyConverter.string(from: amount, maxFractionDigits: maxFractionDigits)
        }
        return ""
    }

}

extension HomeViewModel {
    struct LocalizedStrings {
        static let unavailableMonthlyBudgetTitle: String = "Set a monthly budget"
        static let unavailableMonthlyBudgetSubtitle: String = "Track your spending against a goal and stay on top of your finances every month."
        static let unavailableMonthlyBudgetButtonText: String = "Set my budget"
        static let screenTitle: String = "My Expenses"
        static let monthlyBudgetCardTitle: String = "Total spent this month"
        static let spentSoFarText: String = "Spent so far"
        static let noLimitSetText: String = "No limit set"
        static let avgPerDayText: String = "Avg. per day"
        static let daysLeftText: String = "days left"
        static let remainingText: String = "Remaining"
        static let overByText: String = "Over by"
        static let fullBudgetText: String = "Full budget"
    }

    struct SFSymbols {
        static let searchSymbol: String = "magnifyingglass"
        static let plusSymbol: String = "plus"
    }
}

extension BudgetMonthDomain {
    static func createMockBudgetMonth(
        month: Int,
        year: Int,
        limit: Double?,
        rolloverEnabled: Bool = false,
        rolloverAmount: Double? = nil,
        expenses: [ExpenseDomain] = []
    ) -> BudgetMonthDomain {
        .init(
            month: month,
            year: year,
            limit: limit,
            rolloverEnabled: rolloverEnabled,
            rolloverAmount: rolloverAmount,
            expenses: expenses
        )
    }
}

#if DEBUG
extension [ExpenseDomain] {
    static func mockExpenses(count: Int = 10) -> [ExpenseDomain] {
        var expenses: [ExpenseDomain] = []

        // Addition of 1 to 10
        for amount in 0...count {
            expenses.append(
                .init(
                    amount: Double(amount),
                    date: Calendar.current.date(from: Date.mockDateOfApril2nd) ?? .now,
                    category: ExpenseCategory.allCases.randomElement() ?? .other,
                    notes: nil
                )
            )
        }
        return expenses
    }

    static var onTrackMockExpenses: [ExpenseDomain] {
        .mockExpenses(count: 10)
    }

    static var nearLimitMockExpenses: [ExpenseDomain] {
        .mockExpenses(count: 60)
    }

    static var overBudgetMockExpenses: [ExpenseDomain] {
        .mockExpenses(count: 70)
    }
}
#endif

extension Date {

    // April 2 2026 mock date
    static var mockDateOfApril2nd: DateComponents {
        var components = DateComponents()
        components.month = 4 // April
        components.day = 2
        components.year = 2026
        return components
    }
}
