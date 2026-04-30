//
//  HomeViewModel.swift
//  HomeFeature
//
//  Created by Viswa Kodela on 2026-04-26.
//

import SwiftUI

@MainActor
@Observable
final class HomeViewModel {
    var isBottmSheetPresented: Bool = false
    var bottomViewType: HomeViewBottomSheetType = .none
    
    // MARK: Injected
    private let calendar: Calendar

    init(calendar: Calendar = .current) {
        self.calendar = calendar
    }
    
    func onViewappear() async {
//        let month: Int = calendar.month(from: .now)
//        let year: Int = calendar.year(from: .now)
//        
//        do {
//            let data = try await expenseRepositer.fetchExpenses(month: month, year: year, order: .reverse)
//            print(data)
//        } catch {
//            print("Error")
//        }
    }
    
    func onTapoOfSetBudget() {
        isBottmSheetPresented = true
        bottomViewType = .monthlyBudget
    }
    
    func onTapOfAddNewExpense() {
        isBottmSheetPresented = true
        bottomViewType = .addExpense
    }
    
    func dismissBottomSheet() {
        isBottmSheetPresented = false
        bottomViewType = .none
    }
}
