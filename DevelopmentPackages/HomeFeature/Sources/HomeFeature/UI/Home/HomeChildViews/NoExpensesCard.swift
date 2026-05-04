//
//  NoExpensesCard.swift
//  HomeFeature
//
//  Created by Viswa Kodela on 2026-05-03.
//

import SwiftUI
import MobileDesignSystem

struct NoExpensesCardView: View {

    @Environment(HomeViewModel.self) private var viewModel: HomeViewModel
    @Environment(\.preferredTheme) private var theme: Theme

    var body: some View {
        CardBase(elevation: .low, style: .custom(ThemeProvider(theme).colors.backgroundColors.secondary.color)) {
            HStack {
                Spacer()
                VStack(spacing: 16) {
                    Image(systemName: SFSymbols.receiptSymbol)
                        .padding()
                        .background {
                            ThemeProvider(theme).colors.backgroundColors.primary.color
                        }
                        .foregroundStyle(ThemeProvider(theme).colors.textColors.link.color)
                        .clipShape(RoundedRectangle(cornerRadius: 10))

                    Text(LocalizedStrings.noExpensesTitle)
                        .textStyle(.rowLabel(color: ThemeProvider(theme).colors.textColors.primary.color, bold: true))

                    Text(LocalizedStrings.noExpensesSubtitle)
                        .textStyle(.caption(color: ThemeProvider(theme).colors.textColors.secondary.color))

                    Button {

                    } label: {
                        Text(LocalizedStrings.adddExpenses)
                            .textStyle(.fieldLabel(color: ThemeProvider(theme).colors.textColors.link.color, bold: true))
                    }
                    .buttonStyle(.plain)
                }
                Spacer()
            }
        }
    }

    private struct LocalizedStrings {
        static let adddExpenses: String = "Add expenses"
        static let noExpensesTitle: String = "No expenses yet"
        static let noExpensesSubtitle: String = "Tap + to log your first expense for April."
    }

    private struct SFSymbols {
        static let receiptSymbol: String = "receipt.fill"
    }
}
