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

    init() {
        
    }
    
    func onViewappear() async {
        
    }
    
    func onTapoOfSetBudget() {
        
    }
    
    func onTapOfAddNewExpense() {
        isBottmSheetPresented = true
    }
}
