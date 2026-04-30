//
//  HomeViewModel.swift
//  HomeFeature
//
//  Created by Viswa Kodela on 2026-04-26.
//

import SwiftUI
import ExpenseTrackerCore

@MainActor
@Observable
final class HomeViewModel {
    var isBottomSheetPresented: Bool = false
    var bottomViewType: HomeViewBottomSheetType = .none
    private(set) var budgetMonth: BudgetMonthDomain?

    // MARK: Injected
    private var dataDependency: AppDataDependencies?
    private let calendar: Calendar

    init(calendar: Calendar = .current) {
        self.calendar = calendar
    }

    func initializeDependencies(_ dataDependency: AppDataDependencies?) {
        self.dataDependency = dataDependency
    }

    func onViewAppear() async {
        await fetchBudgetMonth()
    }

    func updateBudgetMonth(with data: BudgetMonthDomain) {
        self.budgetMonth = data
    }

    func onTapoOfSetBudget() {
        isBottomSheetPresented = true
        bottomViewType = .monthlyBudget
    }
    
    func onTapOfAddNewExpense() {
        isBottomSheetPresented = true
        bottomViewType = .addExpense
    }
    
    func dismissBottomSheet() {
        isBottomSheetPresented = false
        bottomViewType = .none
    }
}

private extension HomeViewModel {
    func fetchBudgetMonth() async {
        guard let budgetMonthRepository = dataDependency?.budgetMonthRepository else {
            return
        }

        do {
            let month: Int = calendar.month(from: .now)
            let year: Int = calendar.year(from: .now)
            self.budgetMonth = try await budgetMonthRepository.fetchBudgetFor(month: month, year: year)
            print(budgetMonth)
        } catch {
            print("HomeView Failed with Error 🚨, \(error)")
        }
    }
}

extension HomeViewModel {
    var isBudgetMonthAvailable: Bool {
        budgetMonth != nil
    }
}
