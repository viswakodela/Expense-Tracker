//
//  HomeViewBottomSheet.swift
//  HomeFeature
//
//  Created by Viswa Kodela on 2026-04-27.
//

import SwiftUI

enum HomeViewBottomSheetType {
    case monthlyBudget
    case addExpense
    case none
}

struct HomeViewBottomSheet: View {
    
    @Environment(HomeViewModel.self) var viewModel: HomeViewModel
    
    var body: some View {
        switch viewModel.bottomViewType {
        case .addExpense:
            AddExpenseBottomSheetView()
        case .monthlyBudget:
            MonthlyBudgetView()
        case .none:
            EmptyView()
        }
    }
}
