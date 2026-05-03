//
//  Home+Cards.swift
//  HomeFeature
//
//  Created by Viswa Kodela on 2026-05-02.
//

import SwiftUI
import MobileDesignSystem

struct HomeSurfaceCardView: View {

    @Environment(\.preferredTheme) private var theme: Theme

    private let cardModel: HomeViewModel.CardInfoModel
    private let amountFieldColor: Color
    private let subtitleColor: Color

    init(cardInfoModel: HomeViewModel.CardInfoModel, amountFieldColor: Color, subtitleColor: Color) {
        self.cardModel = cardInfoModel
        self.amountFieldColor = amountFieldColor
        self.subtitleColor = subtitleColor
    }

    var body: some View {
        CardBase.surface {
            VStack(alignment: .leading, spacing: 4) {
                Text(cardModel.title)
                    .textStyle(.caption(color: ThemeProvider(theme).colors.textColors.secondary.color))
                Text(cardModel.content)
                    .textStyle(.sheetTitle(color: amountFieldColor))
                Text(cardModel.subtitle)
                    .textStyle(.caption(color: subtitleColor, bold: cardModel.needsColorForSubtitleField))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

struct BudgetLimitWarningView: View {

    struct BudgetLimitWarningViewConfig {
        let icon: String
        let text: String
        let bgColor: Color
        let textColor: Color
        let strokeColor: Color
        let attributedString: String?
    }

    private let config: BudgetLimitWarningViewConfig

    init(config: BudgetLimitWarningViewConfig) {
        self.config = config
    }

    var body: some View {
        if !config.text.isEmpty {
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(config.bgColor)
                HStack {
                    Image(systemName: config.icon)
                        .resizable()
                        .frame(width: 14, height: 14)
                        .foregroundStyle(config.textColor)
                    Text(config.text)
                        .textStyle(.caption(color: config.textColor, bold: true))
                    Spacer()
                }
                .padding(10)
            }
            .overlay {
                RoundedRectangle(cornerRadius: 10)
                    .stroke(config.strokeColor)
            }
        }
    }
}

#Preview {
    ZStack {
        ThemeProvider(.defaultTheme).colors.brandColors.secondary.color
            .edgesIgnoringSafeArea(.all)
        HomeSurfaceCardView.init(
            cardInfoModel: .init(
                title: "Spent so far",
                content: "$2,146",
                subtitle: "No limit set",
                needsColorForAmountField: true
            ),
            amountFieldColor: ThemeProvider(.defaultTheme).colors.backgroundColors.hero.color,
            subtitleColor: ThemeProvider(.defaultTheme).colors.textColors.secondary.color
        )
    }

}
