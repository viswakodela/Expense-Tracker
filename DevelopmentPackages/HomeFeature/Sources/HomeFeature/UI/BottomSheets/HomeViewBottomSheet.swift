//
//  HomeViewBottomSheet.swift
//  HomeFeature
//
//  Created by Viswa Kodela on 2026-04-27.
//

import SwiftUI
import CoreNavigation

struct HomeViewBottomSheet: View {

    let route: AppSheetRoute
    @Environment(HomeViewModel.self) var viewModel: HomeViewModel

    var body: some View {
        switch route {
        case .addExpense:
            AddExpenseBottomSheetView()
        case .monthlyBudget:
            MonthlyBudgetView(budgetDomain: viewModel.budgetMonthDomain)
        }
    }
}
