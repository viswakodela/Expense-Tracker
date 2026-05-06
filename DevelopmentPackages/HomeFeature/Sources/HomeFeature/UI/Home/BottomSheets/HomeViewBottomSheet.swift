//
//  HomeViewBottomSheet.swift
//  HomeFeature
//
//  Created by Viswa Kodela on 2026-04-27.
//

import SwiftUI
import ExpenseTrackerCore

enum HomeViewBottomSheetType: Sendable, Equatable {
    case monthlyBudget(budget: BudgetMonthDomain?)
    case addExpense
    case none

    static func == (lhs: HomeViewBottomSheetType, rhs: HomeViewBottomSheetType) -> Bool {
        switch (lhs, rhs) {
        case (.monthlyBudget(let lhsBudget), .monthlyBudget(let rhsBudget)):
            return lhsBudget?.id == rhsBudget?.id
            && lhsBudget?.month == rhsBudget?.month
            && lhsBudget?.year == rhsBudget?.year
        case (.addExpense, .addExpense):
            return true
        case (.none, .none):
            return true
        default:
            return false
        }
    }
}

struct HomeViewBottomSheet: View {
    
    @Environment(HomeViewModel.self) var viewModel: HomeViewModel
    
    var body: some View {
        switch viewModel.bottomViewType {
        case .addExpense:
            AddExpenseBottomSheetView()
        case .monthlyBudget(let budgetMonthDomain):
            MonthlyBudgetView(budgetDomain: budgetMonthDomain)
        case .none:
            EmptyView()
        }
    }
}
