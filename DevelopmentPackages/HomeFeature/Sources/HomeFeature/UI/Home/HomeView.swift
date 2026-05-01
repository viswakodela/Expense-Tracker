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
    private typealias LocalizedStrings = HomeViewModel.LocalizedStrings
    private typealias SFSymbols = HomeViewModel.SFSymbols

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
                addExpenseButton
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
                    .progressViewStyle(ETProgressStyle(height: 6, color: heroBudgetModel.progressBarColor))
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
                
                Text(LocalizedStrings.unavailableMonthlyBudgetTitle)
                    .textStyle(.sectionTitle(color: ThemeProvider(theme).colors.textColors.onHero.color))
                
                Text(LocalizedStrings.unavailableMonthlyBudgetSubtitle)
                    .textStyle(.caption(color: ThemeProvider(theme).colors.textColors.onHeroFaint.color))
                    .padding(.bottom, 8)
                
                Button {
                    viewModel.onTapoOfSetBudget()
                } label: {
                    Text(LocalizedStrings.unavailableMonthlyBudgetButtonText)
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
                Text(LocalizedStrings.screenTitle)
                    .textStyle(.pageTitle(color: ThemeProvider(theme).colors.textColors.primary.color))
            }
            .multilineTextAlignment(.leading)

            Spacer()

            Button {
                // TODO: Add searching capability in future.
            } label: {
                Image(systemName: SFSymbols.searchSymbol)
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
    
    private var addExpenseButton: some View {
        Button {
            Task {
                await viewModel.onTapOfAddNewExpense()
            }
        } label: {
            Image(systemName: SFSymbols.plusSymbol)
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

struct ETProgressStyle: ProgressViewStyle {

    let height: CGFloat
    let color: Color

    func makeBody(configuration: Configuration) -> some View {
        let fractionCompleted = configuration.fractionCompleted ?? 0

        return VStack(alignment: .leading) {
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Color.gray.opacity(0.3))
                        .frame(height: height)

                    Capsule()
                        .fill(color)
                        .frame(width: min(CGFloat(fractionCompleted) * geometry.size.width, geometry.size.width), height: height)
                }
            }
        }
    }
}
