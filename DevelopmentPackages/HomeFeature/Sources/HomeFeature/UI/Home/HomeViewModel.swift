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
    private(set) var hasMonthlyBudgetToPresent: Bool = false

    // MARK: Injected
    private var dataDependency: AppDataDependencies?
    private let currencyConverter: CurrencyConverter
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
    }

    /// Updates the hero card when an external budget change is observed (e.g. after setting a new limit).
    func updateBudgetMonth(with data: BudgetMonthDomain) async {
        self.heroBudgetModel = createHeroBudgetModel(from: data)
        self.hasMonthlyBudgetToPresent = data.limit != nil
    }

    /// Presents the monthly budget bottom sheet.
    func onTapoOfSetBudget() {
        isBottomSheetPresented = true
        bottomViewType = .monthlyBudget
    }

    /// Presents the add expense bottom sheet.
    func onTapOfAddNewExpense() async {
        // commenting these for now
        isBottomSheetPresented = true
        bottomViewType = .addExpense

//        #if DEBUG
//        let date: Date = .now
//        let expenseDomain1 = ExpenseDomain(amount: 20, date: date, category: .food, notes: "Test1")
//        let expenseDomain2 = ExpenseDomain(amount: 29.12, date: date, category: .entertainment, notes: "Test2")
//        let expenses = [expenseDomain1, expenseDomain2]
//        for expense in expenses {
//            do {
//                try await dataDependency?.expensesRepository.addExpense(expense, month: calendar.month(from: expense.date), year: calendar.year(from: expense.date))
//            } catch {
//                print(error)
//            }
//        }
//        #endif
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
            self.hasMonthlyBudgetToPresent = budgetMonthDomain?.limit != nil
            self.heroBudgetModel = createHeroBudgetModel(from: budgetMonthDomain)
        } catch {
            print("HomeView Failed with Error 🚨, \(error)")
        }
    }

    /// Converts a `BudgetMonthDomain` into a display-ready `HeroBudgetModel`, formatting
    /// currency strings and mapping budget status to a progress bar color.
    func createHeroBudgetModel(from budget: BudgetMonthDomain?) -> HeroBudgetModel? {
        guard let budget else {
            return nil
        }
        let dollarAmount: String = currencyConverter.string(from: budget.limit, minFractionDigits: 0)
        let roundedPercentageValue: String = numericConverter.string(from: (budget.percentageUsed) * 100, minDecimalPlaces: .zero, maxDecimalPlaces: .zero)
        let percentageUsed: String = "\(roundedPercentageValue) %"
        let totalSpent: String = currencyConverter.string(from: budget.totalSpent, minFractionDigits: 0)
        let remainingBudget: String = currencyConverter.string(from: budget.remaining, minFractionDigits: 0)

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
        static let monthlyBudgetCardTitle: String = "Total spent this month"
    }

    struct SFSymbols {
        static let searchSymbol: String = "magnifyingglass"
        static let plusSymbol: String = "plus"
    }
}
