//
//  ContentView.swift
//  Expense Tracker
//
//  Created by Viswa Kodela on 2026-04-19.
//

import SwiftUI
import MobileDesignSystem
import SwiftData

struct ContentView: View {
    
    @Environment(\.preferredTheme) var theme

    var body: some View {
        ZStack {
            ThemeProvider(theme).colors.backgroundColors.primary.color
            
            Text("Heloo World")
                .textStyle(.pageTitle(color: theme.colors.textColors.primary.color, lineLimit: 5))
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(for: Item.self, inMemory: true)
}
