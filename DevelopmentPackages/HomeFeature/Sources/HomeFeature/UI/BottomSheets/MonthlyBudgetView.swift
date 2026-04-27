//
//  MonthlyBudgetView.swift
//  HomeFeature
//
//  Created by Viswa Kodela on 2026-04-27.
//

import SwiftUI
import MobileDesignSystem

struct MonthlyBudgetView: View {
    
    @Environment(\.preferredTheme) var theme: Theme
    @Environment(HomeViewModel.self) var viewModel: HomeViewModel
    
    var body: some View {
        ScrollView {
            VStack {
                screenTitle
                Spacer()
            }
        }
    }
    
    private var screenTitle: some View {
        HStack(alignment: .center) {
            Text("Monthly Budget")
                .textStyle(.pageTitle(color: ThemeProvider(theme).colors.textColors.primary.color))
            Spacer()
            Button {
                viewModel.dismissBottomSheet()
            } label: {
                Image(systemName: "xmark")
                    .padding(4)
                    .frame(width: 36, height: 36)
                    .background(ThemeProvider(theme).colors.backgroundColors.tertiary.color)
                    .foregroundStyle(.gray)
                    .clipShape(.circle)
                    .contentShape(Rectangle())
            }
        }
    }
}

#Preview {
    MonthlyBudgetView()
        .environment(HomeViewModel())
}
