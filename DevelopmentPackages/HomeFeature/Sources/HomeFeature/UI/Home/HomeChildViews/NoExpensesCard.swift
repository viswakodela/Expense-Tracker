//
//  NoExpensesCard.swift
//  HomeFeature
//
//  Created by Viswa Kodela on 2026-05-03.
//

import SwiftUI
import MobileDesignSystem
import Utilities

struct NoExpensesCardView: View {

    @Environment(HomeViewModel.self) private var viewModel: HomeViewModel
    @Environment(\.preferredTheme) private var theme: Theme
    private let dateConverter: DateConverter

    init(dateConverter: DateConverter = .shared) {
        self.dateConverter = dateConverter
    }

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

                    Text(LocalizedStrings.noExpenseSubtitle(with: dateConverter.fullMonth(from: .now)))
                            .textStyle(.caption(color: ThemeProvider(theme).colors.textColors.secondary.color))
                            .multilineTextAlignment(.center)

                    Button {
                        viewModel.onTapOfAddNewExpense()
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
        static func noExpenseSubtitle(with month: AttributedString) -> AttributedString {
            AttributedString("Tap + to log your first expense for") + " " + month + "."
        }
    }

    private struct SFSymbols {
        static let receiptSymbol: String = "receipt.fill"
    }
}
