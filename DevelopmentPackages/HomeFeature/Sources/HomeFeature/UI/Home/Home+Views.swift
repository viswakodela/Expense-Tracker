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

    init(cardInfoModel: HomeViewModel.CardInfoModel) {
        self.cardModel = cardInfoModel
    }

    var body: some View {
        CardBase.surface {
            VStack(alignment: .leading, spacing: 4) {
                Text(cardModel.title)
                    .textStyle(.caption(color: ThemeProvider(theme).colors.textColors.secondary.color))
                Text(cardModel.content)
                    .textStyle(.sheetTitle(color: ThemeProvider(theme).colors.textColors.primary.color))
                Text(cardModel.subtitle)
                    .textStyle(.caption(color: ThemeProvider(theme).colors.textColors.secondary.color))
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
                subtitle: "No limit set"
            )
        )
    }

}
