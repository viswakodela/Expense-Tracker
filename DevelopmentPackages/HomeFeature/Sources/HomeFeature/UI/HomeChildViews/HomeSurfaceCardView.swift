//
//  HomeSurfaceCardView.swift
//  HomeFeature
//
//  Created by Viswa Kodela on 2026-05-02.
//

import SwiftUI
import MobileDesignSystem

struct HomeSurfaceCardView: View {

    @Environment(\.preferredTheme) private var theme: Theme

    @State private var contentText: String
    private let cardModel: HomeViewModel.CardInfoModel
    private let amountFieldColor: Color
    private let subtitleColor: Color

    init(cardInfoModel: HomeViewModel.CardInfoModel, amountFieldColor: Color, subtitleColor: Color) {
        self.contentText = cardInfoModel.content
        self.cardModel = cardInfoModel
        self.amountFieldColor = amountFieldColor
        self.subtitleColor = subtitleColor
    }

    var body: some View {
        CardBase.surface {
            VStack(alignment: .leading, spacing: 4) {
                Text(cardModel.title)
                    .textStyle(.caption(color: ThemeProvider(theme).colors.textColors.secondary.color))
                Text(contentText)
                    .textStyle(.sheetTitle(color: amountFieldColor))
                    .contentTransition(.numericText())
                Text(cardModel.subtitle)
                    .textStyle(.caption(color: subtitleColor, bold: cardModel.needsColorForSubtitleField))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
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
