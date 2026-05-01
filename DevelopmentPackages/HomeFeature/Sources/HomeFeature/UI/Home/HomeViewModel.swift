//
//  HomeViewModel.swift
//  HomeFeature
//
//  Created by Viswa Kodela on 2026-04-26.
//

import SwiftUI
import ExpenseTrackerCore
import MobileDesignSystem

@MainActor
@Observable
final class HomeViewModel {
    // MARK: Observables
    var isBottomSheetPresented: Bool = false
    var bottomViewType: HomeViewBottomSheetType = .none
    private(set) var heroBudgetModel: HeroBudgetModel?

    // MARK: Injected
    private var dataDependency: AppDataDependencies?
    private let currencyConverter: CurrencyConverter
    private let calendar: Calendar

    init(currencyConverter: CurrencyConverter = .shared, calendar: Calendar = .current) {
        self.currencyConverter = currencyConverter
        self.calendar = calendar
    }

    /// Injects the data layer dependencies required for repository access.
    func initializeDependencies(_ dataDependency: AppDataDependencies?) {
        self.dataDependency = dataDependency
    }

    /// Called when the home view appears; triggers an initial budget fetch for the current month.
    func onViewAppear() async {
        await fetchBudgetMonth()
    }

    /// Updates the hero card when an external budget change is observed (e.g. after setting a new limit).
    func updateBudgetMonth(with data: BudgetMonthDomain) async {
        self.heroBudgetModel = await createHeroBudgetModel(from: data)
    }

    /// Presents the monthly budget bottom sheet.
    func onTapoOfSetBudget() {
        isBottomSheetPresented = true
        bottomViewType = .monthlyBudget
    }

    /// Presents the add expense bottom sheet.
    func onTapOfAddNewExpense() {
        isBottomSheetPresented = true
        bottomViewType = .addExpense
    }

    /// Dismisses any active bottom sheet and resets its type.
    func dismissBottomSheet() {
        isBottomSheetPresented = false
        bottomViewType = .none
    }
}

// MARK: Private
private extension HomeViewModel {
    /// Fetches the budget record for the current month/year and populates `heroBudgetModel`.
    func fetchBudgetMonth() async {
        guard let budgetMonthRepository = dataDependency?.budgetMonthRepository else {
            return
        }

        do {
            let month: Int = calendar.month(from: .now)
            let year: Int = calendar.year(from: .now)
            let budgetMonthDomain: BudgetMonthDomain? = try await budgetMonthRepository.fetchBudgetFor(month: month, year: year)
            self.heroBudgetModel = await createHeroBudgetModel(from: budgetMonthDomain)
        } catch {
            print("HomeView Failed with Error 🚨, \(error)")
        }
    }

    /// Converts a `BudgetMonthDomain` into a display-ready `HeroBudgetModel`, formatting
    /// currency strings and mapping budget status to a progress bar color.
    func createHeroBudgetModel(from budget: BudgetMonthDomain?) async -> HeroBudgetModel? {
        guard let budget else {
            return nil
        }
        let dollarAmount: String = await currencyConverter.string(from: budget.limit, minFractionDigits: 0)
        let percentageUsed: String = "\(budget.percentageUsed) %"
        let totalSpent: String = await currencyConverter.string(from: budget.totalSpent, minFractionDigits: 0)
        let remainingBudget: String = await currencyConverter.string(from: budget.remaining, minFractionDigits: 0)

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
            cardTitle: "Total spent this month",
            percentageValue: Float(budget.percentageUsed),
            percentageUsedText: percentageUsed,
            remainingAmountText: remainingBudget,
            totalSpent: totalSpent,
            progressBarColor: progressBarColor
        )
    }
}

extension HomeViewModel {
    struct LocalizedStrings {
        static let unavailableMonthlyBudgetTitle: String = "Set a monthly budget"
        static let unavailableMonthlyBudgetSubtitle: String = "Track your spending against a goal and stay on top of your finances every month."
        static let unavailableMonthlyBudgetButtonText: String = "Set my budget"
        static let screenTitle: String = "My Expenses"
    }

    struct SFSymbols {
        static let searchSymbol: String = "magnifyingglass"
        static let plusSymbol: String = "plus"
    }
}
