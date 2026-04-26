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
        ScrollView(.vertical) {
            heroCard
        }
    }
    
    private var heroCard: some View {
        CardBase.hero {
            VStack(spacing: 8) {
                Text("🎯")
                    .textStyle(.sheetTitle())
                    .padding(8)
                    .background {
                        Rectangle()
                            .fill(ThemeProvider(theme).colors.primaryColors.gradientStart.color)
                            .cornerRadius(16)
                    }
                
                Text("Set a monthly budget")
                    .textStyle(.sectionTitle(color: ThemeProvider(theme).colors.textColors.onHero.color))
                
                Text("Track your spending against a goal and stay on top of your finances every month.")
                    .textStyle(.caption(color: ThemeProvider(theme).colors.textColors.onHeroFaint.color))
            }
            .padding(8)
            .multilineTextAlignment(.center)
        }
        .padding(.horizontal, 16)
    }
}

#Preview {
    HomeView()
}
