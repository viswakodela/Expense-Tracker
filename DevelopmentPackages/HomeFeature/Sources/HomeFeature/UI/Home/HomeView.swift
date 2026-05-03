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
                    VStack(spacing: 14) {
                        navigationHeader
                        heroCardView
                        cardModels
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

    @ViewBuilder
    private var heroCardView: some View {
        if let heroBudgetModel = viewModel.heroBudgetModel, viewModel.hasMonthlyBudgetToPresent {
            createMonthlyBudgetView(from: heroBudgetModel)
        } else {
            setBudgetLimitCard
        }
    }

    private var cardModels: some View {
        HStack(spacing: 14) {
            ForEach(viewModel.cardInfoModels) { model in
                let amountColor: Color = model.needsColorForAmountField ? infoCardBudgetStatusAmountTextColor : ThemeProvider(theme).colors.textColors.primary.color
                let subtitleColor: Color = model.needsColorForSubtitleField ? infoCardBudgetStatusSubtitleTextColor : ThemeProvider(theme).colors.textColors.secondary.color
                HomeSurfaceCardView(cardInfoModel: model, amountFieldColor: amountColor, subtitleColor: subtitleColor)
            }
        }
        .frame(maxWidth: .infinity)
        .ignoresSafeArea(edges: .horizontal)
    }

    private func createMonthlyBudgetView(from heroBudgetModel: HeroBudgetModel) -> some View {
        CardBase(elevation: .high, style: .custom(heroCardBackground)) {
            VStack(alignment: .leading, spacing: 8) {
                Text(heroBudgetModel.cardTitle)
                    .textStyle(.fieldLabel(color: ThemeProvider(theme).colors.textColors.onHeroMuted.color))
                Text(heroBudgetModel.totalSpent)
                    .textStyle(.displayHero(color: ThemeProvider(theme).colors.textColors.onHero.color))
                budgetWarningView
                ProgressView(value: heroBudgetModel.progressBarValue, total: 1)
                    .createETProgressViewStyle(with: 6, color: heroBudgetModel.progressBarColor)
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

    @ViewBuilder
    private var budgetWarningView: some View {
        if let budgetStatus = viewModel.budgetStatus {
            if budgetStatus == .overBudget {
                let text: String = String(format: LocalizedStrings.budgetStatusOverBudgetText, viewModel.overSpentAmountText(maxFractionDigits: 2))
                let bgColor: Color = ThemeProvider(theme).colors.semanticColors.dangerBannerBackground
                let strokeColor: Color = ThemeProvider(theme).colors.semanticColors.dangerBannerBorder
                let textColor: Color = ThemeProvider(theme).colors.semanticColors.danger.color
                let config: BudgetLimitWarningViewConfig = .init(bgColor: bgColor, strokeColor: strokeColor)
                RoundedBackground(config: config) {
                    createBudgetLimitHStackView(
                        text: text,
                        textColor: textColor,
                        systemIcon: SFSymbols.exclamationCircleSymbol,
                        config: config
                    )
                }
            } else if budgetStatus == .nearLimit {
                let text: String = String(format: LocalizedStrings.budgetStatusNearBudgetText, viewModel.remainingAmountText(maxFractionDigits: 2))
                let bgColor: Color = ThemeProvider(theme).colors.semanticColors.warningBannerBackground
                let strokeColor: Color = ThemeProvider(theme).colors.semanticColors.warningBannerBorder
                let textColor: Color = ThemeProvider(theme).colors.semanticColors.warning.color
                let config: BudgetLimitWarningViewConfig = .init(bgColor: bgColor, strokeColor: strokeColor)
                RoundedBackground(config: config) {
                    createBudgetLimitHStackView(
                        text: text,
                        textColor: textColor,
                        systemIcon: SFSymbols.exclamationTriangleSymbol,
                        config: config
                    )
                }
            }
        } else {
            EmptyView()
        }
    }

    private func createBudgetLimitHStackView(text: String, textColor: Color, systemIcon: String, config: BudgetLimitWarningViewConfig) -> some View {
        HStack {
            Image(systemName: SFSymbols.exclamationCircleSymbol)
                .resizable()
                .frame(width: 14, height: 14)
                .foregroundStyle(textColor)
            Text(text)
                .textStyle(.caption(color: textColor, bold: true))
            Spacer()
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
                    viewModel.onTapOfSetBudget()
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
                Text(Date().formatted(date: .abbreviated, time: .omitted))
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

private extension HomeView {
    var heroCardBackground: Color {
        switch viewModel.budgetStatus {
        case .onTrack:
            ThemeProvider(theme).colors.backgroundColors.hero.color
        case .nearLimit:
            ThemeProvider(theme).colors.backgroundColors.heroWarning.color
        case .overBudget:
            ThemeProvider(theme).colors.backgroundColors.heroDanger.color
        default:
            ThemeProvider(theme).colors.backgroundColors.hero.color
        }
    }

    var infoCardBudgetStatusAmountTextColor: Color {
        guard let budgetStatus = viewModel.budgetStatus else {
            return ThemeProvider(theme).colors.textColors.primary.color
        }
        switch budgetStatus {
        case .onTrack:
            return ThemeProvider(theme).colors.textColors.primary.color
        case .nearLimit:
            return ThemeProvider(theme).colors.semanticColors.warning.color
        case .overBudget:
            return ThemeProvider(theme).colors.semanticColors.danger.color
        }
    }

    var infoCardBudgetStatusSubtitleTextColor: Color {
        guard let budgetStatus = viewModel.budgetStatus else {
            return ThemeProvider(theme).colors.textColors.secondary.color
        }
        switch budgetStatus {
        case .onTrack:
            return ThemeProvider(theme).colors.semanticColors.success.color
        case .nearLimit:
            return ThemeProvider(theme).colors.semanticColors.warning.color
        case .overBudget:
            return ThemeProvider(theme).colors.semanticColors.danger.color
        }
    }
}

#if DEBUG
#Preview {
    HomeView()
        .preferredTheme(.defaultTheme)
}
#endif // DEBUG
