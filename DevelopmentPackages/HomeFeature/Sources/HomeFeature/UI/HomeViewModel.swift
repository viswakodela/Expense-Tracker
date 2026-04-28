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

    init() {
        
    }
    
    func onViewappear() async {
        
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
