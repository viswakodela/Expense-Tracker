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
import CoreNavigation

@MainActor
@Observable
final class HomeViewModel {
    // MARK: Observables
    private(set) var budgetMonthDomain: BudgetMonthDomain?

    // ChildViewModels
    private(set) var heroCardViewModel: HeroCardViewModel?
    private(set) var recentExpensesViewModel: RecentTransactionsViewModel?
    private(set) var surfaceCardViewModels: [SurfaceCardViewModel] = []

    // MARK: Injected
    private let navigationHandler: any NavigationRouter
    private let expensesRepository: any ExpenseRepositoryType
    private let budgetMonthRepository: any BudgetMonthRepositoryType
    let currencyConverter: CurrencyConverter
    private let dateConverter: DateConverter
    private let numericConverter: NumericConverter
    private let calendar: Calendar

    init(
        navigationHandler: any NavigationRouter,
        dependencies: AppDependencies = .shared,
        currencyConverter: CurrencyConverter = .shared,
        dateConverter: DateConverter = .shared,
        numericConverter: NumericConverter = .default,
        calendar: Calendar = .current
    ) {
        self.navigationHandler = navigationHandler
        self.expensesRepository = dependencies.expensesRepository
        self.budgetMonthRepository = dependencies.budgetMonthRepository
        self.currencyConverter = currencyConverter
        self.dateConverter = dateConverter
        self.numericConverter = numericConverter
        self.calendar = calendar
        initializeChildViewModels()
    }

    /// Called when the home view appears; triggers an initial budget fetch for the current month.
    func onViewAppear() async {
        await fetchBudgetMonth()
        let orphanedExpenses: [ExpenseDomain] = await fetchOrphanedExpenses()

        heroCardViewModel?.update(with: budgetMonthDomain)
        surfaceCardViewModels.forEach { $0.update(with: budgetMonthDomain, orphanedExpenses: orphanedExpenses) }
        await recentExpensesViewModel?.updateData(with: expensesRepository)
    }

    private func initializeChildViewModels() {
        self.heroCardViewModel = HeroCardViewModel(currencyConverter: currencyConverter, numericConverter: numericConverter)
        self.recentExpensesViewModel = RecentTransactionsViewModel(dateConverter: dateConverter, currencyConverter: currencyConverter, calendar: calendar)
        self.surfaceCardViewModels = [
            SurfaceCardViewModel(role: .budgetStatus, currencyConverter: currencyConverter, dateConverter: dateConverter, calendar: calendar),
            SurfaceCardViewModel(role: .avgPerDay, currencyConverter: currencyConverter, dateConverter: dateConverter, calendar: calendar)
        ]
    }

    func onTapOfSetBudget() {
        navigationHandler.handle(.sheet(.monthlyBudget))
    }

    func onTapOfUpdateBudget() {
        navigationHandler.handle(.sheet(.monthlyBudget))
    }

    func onTapOfAddNewExpense() {
        navigationHandler.handle(.sheet(.addExpense))
    }

    func dismissBottomSheet(withRefresh shouldRefresh: Bool = true) async {
        navigationHandler.handle(.dismiss)
        if shouldRefresh {
            await refreshHomePage()
        }
    }
}

// MARK: Private
private extension HomeViewModel {
    func refreshHomePage() async {
        await onViewAppear()
    }
    func fetchBudgetMonth() async {
        do {
            let month: Int = dateConverter.month(from: .now)
            let year: Int = dateConverter.year(from: .now)
            self.budgetMonthDomain = try await budgetMonthRepository.fetchBudgetFor(month: month, year: year)
//            #if DEBUG
//            self.budgetMonthDomain = .createMockBudgetMonth(month: 4, year: 2026, limit: 2000, rolloverEnabled: true, rolloverAmount: 0, expenses: .onTrackMockExpenses)
//            #else
//            self.budgetMonthDomain = try await budgetMonthRepository.fetchBudgetFor(month: month, year: year)
//            #endif
        } catch {
            print("HomeView Failed with Error 🚨, \(error)")
        }
    }

    func fetchOrphanedExpenses() async -> [ExpenseDomain] {
        let date: Date = .now
        let startDate = dateConverter.startOfMonth(for: date)
        let endDate = dateConverter.endOfMonth(for: date)
        do {
            return try await expensesRepository.fetchOrphanedExpenses(between: startDate, and: endDate, sortOption: .dateDescending, fetchLimit: .max)
        } catch {
            print("Error fetching orphaned models: \(error)")
            return []
        }
    }

}

extension HomeViewModel {
    var hasMonthlyBudgetToPresent: Bool {
        budgetMonthDomain?.limit != nil
    }

    var monthlyBudgetMode: MonthlyBudgetViewModel.Mode {
        guard let domain = budgetMonthDomain, let limit = domain.limit else {
            return .add
        }
        return .edit(
            limit: limit,
            rolloverEnabled: domain.rolloverEnabled,
            month: domain.month,
            year: domain.year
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
