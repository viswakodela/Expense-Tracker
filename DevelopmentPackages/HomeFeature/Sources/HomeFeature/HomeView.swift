//
//  HomeView.swift
//  HomeFeature
//
//  Created by Viswa Kodela on 2026-04-25.
//

import SwiftUI
import MobileDesignSystem

public struct HomeView: View {
    
    @Environment(\.preferredTheme) var theme: Theme
    
    public init() {}
    
    public var body: some View {
        Text("Home")
            .textStyle(.tabLabel(color: ThemeProvider(theme).colors.textColors.primary.color))
            .navigationTitle("Home")
    }
}
