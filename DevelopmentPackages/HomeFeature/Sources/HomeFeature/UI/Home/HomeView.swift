//
//  HomeView.swift
//  HomeFeature
//
//  Created by Viswa Kodela on 2026-04-25.
//

import SwiftUI
import MobileDesignSystem
import ExpenseTrackerCore

public struct HomeView: View {
    
    @Environment(\.preferredTheme) private var theme: Theme
    @Environment(\.appDataDependencies) private var dataDependencies: AppDataDependencies?
    @State private var viewModel: HomeViewModel
    
    public init() {
        self.viewModel = .init()
    }
    
    public var body: some View {
        ZStack {
            ThemeProvider(theme).colors.backgroundColors.primary.color
                .edgesIgnoringSafeArea(.all)
            ZStack(alignment: .bottomTrailing) {
                ScrollView(.vertical) {
                    VStack {
                        navigationHeader
                        if let heroBudgetModel = viewModel.heroBudgetModel {
                            remainingMonthlyBudgetCard(from: heroBudgetModel)
                        } else {
                            setBudgetLimitCard
                        }
                    }
                    .padding(.horizontal, 16)
                }
                addExpenseButon
                    .padding([.all], 32)
            }
        }
        .toolbar(.hidden)
        .task {
            viewModel.initializeDependencies(dataDependencies)
            await viewModel.onViewAppear()
        }
        .bottomSheet(isPresented: $viewModel.isBottomSheetPresented) {
            HomeViewBottomSheet()
                .environment(viewModel)
        }
    }

    private func remainingMonthlyBudgetCard(from heroBudgetModel: HeroBudgetModel) -> some View {
        CardBase.hero {
            VStack(alignment: .leading, spacing: 8) {
                Text(heroBudgetModel.cardTitle)
                    .textStyle(.fieldLabel(color: ThemeProvider(theme).colors.textColors.onHeroMuted.color))
                Text(heroBudgetModel.totalSpent)
                    .textStyle(.displayHero(color: ThemeProvider(theme).colors.textColors.onHero.color))
                ProgressView(value: heroBudgetModel.progressBarValue, total: 1)
                    .tint(heroBudgetModel.progressBarColor)
                HStack {
                    if !heroBudgetModel.usedAmountOutOfAvailable.isEmpty {
                        Text(heroBudgetModel.usedAmountOutOfAvailable)
                            .textStyle(.caption(color: ThemeProvider(theme).colors.textColors.onHeroFaint.color))
                        Spacer()
                        Text(heroBudgetModel.percentageUsedText)
                            .textStyle(.caption(color: heroBudgetModel.progressBarColor, bold: true))
                    }
                }
            }
        }
    }

    private var setBudgetLimitCard: some View {
        CardBase.hero {
            VStack(spacing: 8) {
                Text("🎯")
                    .textStyle(.sheetTitle())
                    .padding(12)
                    .clipShape(.capsule)
                    .cornerRadius(16)
                    .background {
                        Rectangle()
                            .fill(ThemeProvider(theme).colors.textColors.link.color.opacity(0.5))
                            .cornerRadius(16)
                    }
                
                Text("Set a monthly budget")
                    .textStyle(.sectionTitle(color: ThemeProvider(theme).colors.textColors.onHero.color))
                
                Text("Track your spending against a goal and stay on top of your finances every month.")
                    .textStyle(.caption(color: ThemeProvider(theme).colors.textColors.onHeroFaint.color))
                    .padding(.bottom, 8)
                
                Button {
                    viewModel.onTapoOfSetBudget()
                } label: {
                    Text("Set my budget")
                        .textStyle(.primaryButton(color: ThemeProvider(theme).colors.textColors.onHero.color))
                }
                .buttonStyle(.primary)
            }
            .padding(8)
            .multilineTextAlignment(.center)
        }
    }

    private var navigationHeader: some View {
        HStack(alignment: .lastTextBaseline) {
            VStack(alignment: .leading) {
                Text("April 2026")
                    .textStyle(.fieldLabel(color: ThemeProvider(theme).colors.textColors.secondary.color))
                Text("My Expenses")
                    .textStyle(.pageTitle(color: ThemeProvider(theme).colors.textColors.primary.color))
            }
            .multilineTextAlignment(.leading)

            Spacer()

            Button {
                
            } label: {
                Image(systemName: "magnifyingglass")
                    .padding(8)
                    .background {
                        ThemeProvider(theme).colors.backgroundColors.quaternary.color
                    }
                    .foregroundStyle(ThemeProvider(theme).colors.textColors.link.color)
                    .clipShape(.circle)
            }

        }
        .padding(.top, 8)
    }
    
    private var addExpenseButon: some View {
        Button {
            viewModel.onTapOfAddNewExpense()
        } label: {
            Image(systemName: "plus")
                .foregroundStyle(ThemeProvider(theme).colors.textColors.onHero.color)
        }
        .padding(16)
        .frame(width: 64, height: 64)
        .background {
            ThemeProvider(theme).colors.textColors.link.color
        }
        .clipShape(.circle)
        .buttonStyle(.primary)
        .shadow(for: .high, color: ThemeProvider(theme).colors.backgroundColors.hero.color)
    }
}

#if DEBUG
#Preview {
    HomeView()
        .preferredTheme(.defaultTheme)
}
#endif // DEBUG
