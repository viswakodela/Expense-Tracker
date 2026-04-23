//
//  ContentView.swift
//  Expense Tracker
//
//  Created by Viswa Kodela on 2026-04-19.
//

import SwiftUI
import MobileDesignSystem

struct HomeView: View {
    
    @Environment(\.preferredTheme) var theme: Theme

    var body: some View {
        ZStack {
            ThemeProvider(theme).colors.backgroundColors.primary.color
                .ignoresSafeArea()
            Text("Hello, World!")
                .textStyle(.primaryButton())
        }
    }
}

#Preview {
    HomeView()
}
