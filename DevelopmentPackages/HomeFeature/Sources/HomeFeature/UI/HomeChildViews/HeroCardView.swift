import SwiftUI
import MobileDesignSystem

struct HeroCardView: View {

    @Environment(\.preferredTheme) private var theme: Theme
    @Environment(HomeViewModel.self) private var parentViewModel: HomeViewModel

    @Bindable var viewModel: HeroCardViewModel
    @State private var amount: String
    @State private var percentageText: String

    init(viewModel: HeroCardViewModel) {
        self.viewModel = viewModel
        self._amount = State(initialValue: viewModel.totalSpent)
        self._percentageText = State(initialValue: viewModel.percentageUsedText)
    }

    var body: some View {
        CardBase(elevation: .high, style: .custom(heroCardBackground)) {
            VStack(alignment: .leading, spacing: 8) {
                Text(viewModel.cardTitle)
                    .textStyle(.fieldLabel(color: ThemeProvider(theme).colors.textColors.onHeroMuted.color))

                Text(amount)
                    .textStyle(.displayHero(color: ThemeProvider(theme).colors.textColors.onHero.color))
                    .contentTransition(.numericText())

                budgetWarningView
                rollOverWarningView

                ProgressView(value: viewModel.progressBarValue, total: 1)
                    .createETProgressViewStyle(with: 6, color: viewModel.progressBarColor)
                    .animation(.easeInOut, value: viewModel.progressBarValue)

                HStack {
                    if !viewModel.usedAmountOutOfAvailable.isEmpty {
                        Group {
                            Text(viewModel.usedAmountOutOfAvailable)
                                .textStyle(.caption(color: ThemeProvider(theme).colors.textColors.onHeroFaint.color))
                            Button {
                                parentViewModel.onTapOfUpdateBudget()
                            } label: {
                                Image(systemName: SFSymbols.editSymbol)
                                    .textStyle(.caption(color: ThemeProvider(theme).colors.textColors.onHeroFaint.color))
                            }
                        }
                        .onTapGesture {
                            parentViewModel.onTapOfSetBudget()
                        }

                        Spacer()
                        Text(percentageText)
                            .textStyle(.caption(color: viewModel.progressBarColor, bold: true))
                            .contentTransition(.numericText())
                    }
                }
            }
        }
        .onChange(of: viewModel.totalSpent) { _, newValue in
            withAnimation(.easeInOut) { amount = newValue }
        }
        .onChange(of: viewModel.percentageUsedText) { _, newValue in
            withAnimation(.easeInOut) { percentageText = newValue }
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
                let bgColor: Color = ThemeProvider(theme).colors.semanticColors.dangerBannerBackground
                let strokeColor: Color = ThemeProvider(theme).colors.semanticColors.dangerBannerBorder
                let textColor: Color = ThemeProvider(theme).colors.semanticColors.danger.color
                let config: BudgetLimitWarningViewConfig = .init(bgColor: bgColor, strokeColor: strokeColor)
                let text = String(format: LocalizedStrings.overBudgetText, viewModel.overSpentAmountText)
                RoundedBackground(config: config) {
                    warningRow(text: text, textColor: textColor, config: config)
                }
            } else if budgetStatus == .nearLimit {
                let bgColor: Color = ThemeProvider(theme).colors.semanticColors.warningBannerBackground
                let strokeColor: Color = ThemeProvider(theme).colors.semanticColors.warningBannerBorder
                let textColor: Color = ThemeProvider(theme).colors.semanticColors.warning.color
                let config: BudgetLimitWarningViewConfig = .init(bgColor: bgColor, strokeColor: strokeColor)
                let text = String(format: LocalizedStrings.nearLimitText, viewModel.remainingAmountText)
                RoundedBackground(config: config) {
                    warningRow(text: text, textColor: textColor, config: config)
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

    private func warningRow(text: String, textColor: Color, config: BudgetLimitWarningViewConfig) -> some View {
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
        static let nearLimitText = "Only %@ remaining — near your limit"
        static let overBudgetText = "Over budget by %@"
    }
    struct SFSymbols {
        static let repeatSymbol = "repeat"
        static let exclamationTriangleSymbol = "exclamationmark.triangle"
        static let exclamationCircleSymbol = "exclamationmark.circle"
        static let editSymbol = "square.and.pencil"
    }
}
