//
//  Home+Card.swift
//  HomeFeature
//
//  Created by Viswa Kodela on 2026-05-03.
//

import SwiftUI
import MobileDesignSystem


struct HeroCardView: View {
    @Environment(\.preferredTheme) private var theme: Theme
    @Environment(HomeViewModel.self) private var viewModel: HomeViewModel

    @State private var amount: String
    @State private var percentageText: String
    let heroBudgetModel: HeroCardModel

    init(heroBudgetModel: HeroCardModel) {
        self.amount = heroBudgetModel.totalSpent
        self.percentageText = heroBudgetModel.percentageUsedText
        self.heroBudgetModel = heroBudgetModel
    }

    var body: some View {
        CardBase(elevation: .high, style: .custom(heroCardBackground)) {
            VStack(alignment: .leading, spacing: 8) {
                Text(heroBudgetModel.cardTitle)
                    .textStyle(.fieldLabel(color: ThemeProvider(theme).colors.textColors.onHeroMuted.color))

                Text(amount)
                    .textStyle(.displayHero(color: ThemeProvider(theme).colors.textColors.onHero.color))
                    .contentTransition(.numericText())

                budgetWarningView
                rollOverWarningView

                ProgressView(value: heroBudgetModel.progressBarValue, total: 1)
                    .createETProgressViewStyle(with: 6, color: heroBudgetModel.progressBarColor)
                    .animation(.easeInOut, value: heroBudgetModel.progressBarValue)

                HStack {
                    if !heroBudgetModel.usedAmountOutOfAvailable.isEmpty {
                        Group {
                            Text(heroBudgetModel.usedAmountOutOfAvailable)
                                .textStyle(.caption(color: ThemeProvider(theme).colors.textColors.onHeroFaint.color))
                            Button {
                                viewModel.onTapOfUpdateBudget()
                            } label: {
                                Image(systemName: SFSymbols.editSymbol)
                                    .textStyle(.caption(color: ThemeProvider(theme).colors.textColors.onHeroFaint.color))
                            }
                        }
                        .onTapGesture {
                            viewModel.onTapOfSetBudget()
                        }

                        Spacer()
                        Text(percentageText)
                            .textStyle(.caption(color: heroBudgetModel.progressBarColor, bold: true))
                            .contentTransition(.numericText())
                    }
                }
            }
        }
        .onChange(of: heroBudgetModel) { _, newValue in
            withAnimation(.easeInOut) {
                amount = newValue.totalSpent
                percentageText = newValue.percentageUsedText
            }
        }
    }

    @ViewBuilder
    private var rollOverWarningView: some View {
        let (foregroundColor, backgroundColor) = viewModel.rollOverBadgeColors(with: theme)
        if let foregroundColor, let backgroundColor, let rollOverText = viewModel.rollOverText {
            RollOverBadgeView(
                icon: SFSymbols.repeatSymbol,
                text: rollOverText,
                foregroundColor: foregroundColor,
                backgroundColor: backgroundColor
            )
            .frame(maxWidth: .infinity, alignment: .leading)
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
        }
    }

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

}

extension HeroCardView {
    struct LocalizedStrings {
        static let budgetStatusNearBudgetText: String = "Only %@ remaining — near your limit"
        static let budgetStatusOverBudgetText: String = "Over budget by %@"
    }
    struct SFSymbols {
        static let repeatSymbol: String = "repeat"
        static let exclamationTriangleSymbol: String = "exclamationmark.triangle"
        static let exclamationCircleSymbol: String = "exclamationmark.circle"
        static let editSymbol: String = "square.and.pencil"
    }
}

fileprivate extension HomeViewModel {

    func rollOverBadgeColors(with theme: Theme) -> (foreground: Color?, background: Color?) {
        guard let heroCardModel else { return (nil, nil) }
        switch heroCardModel.rollOverStatus {
        case .negative:
            let fg = ThemeProvider(theme).colors.semanticColors.warning.color
            return (fg, fg.opacity(0.2))
        case .positive:
            let fg = ThemeProvider(theme).colors.semanticColors.success.color
            return (fg, fg.opacity(0.2))
        case .neutral:
            let fg = ThemeProvider(theme).colors.textColors.onHeroCents.color
            return (fg, ThemeProvider(theme).colors.backgroundColors.secondary.color)
        default:
            return (nil, nil)
        }
    }

    var rollOverText: String? {
        guard let heroCardModel else { return nil }
        switch heroCardModel.rollOverStatus {
        case .negative(let value):
            let amount: String = currencyConverter.string(from: value)
            return "\(amount) from March"
        case .positive(let value):
            let amount: String = currencyConverter.string(from: value)
            return "+\(amount) rolled over from March"
        case .neutral:
            return "Nothing to roll over from March"
        case .none:
            return nil
        }
    }
}
