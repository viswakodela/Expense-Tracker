//
//  RecentTransactionsView.swift
//  HomeFeature
//
//  Created by Viswa Kodela on 2026-05-05.
//

import SwiftUI
import MobileDesignSystem
import ExpenseTrackerCore

struct RecentTransactionsView: View {

    @Environment(\.preferredTheme) private var theme: Theme
    @Environment(HomeViewModel.self) private var parentViewModel: HomeViewModel
    @Environment(\.appDataDependencies) private var dataDependencies: AppDataDependencies?

    @Bindable var viewModel: RecentTransactionsViewModel

    var body: some View {
        CardBase(elevation: .low, style: .surface, padding: .init(top: viewModel.hasNoExpenses ? 40 : 8, leading: 0, bottom: viewModel.hasNoExpenses ? 40 : 8, trailing: 0)) {
            if viewModel.hasNoExpenses {
                noExpensesCard
            } else {
                expensesList
            }
        }
    }

    private var expensesList: some View {
        VStack{
            ForEach(viewModel.rows) { transactionItem in
                Button {

                } label: {
                    transactionRow(for: transactionItem)
                        .padding(.vertical, 8)
                        .padding(.horizontal, 20)
                }
                if transactionItem.id != viewModel.rows.last?.id {
                    Divider()
                }
            }
        }
    }

    private func transactionRow(for transactionItem: RecentTransactionsViewModel.TransactionRowItem) -> some View {
        HStack(spacing: 12) {
            Text(transactionItem.categoryEmoji)
                .font(.callout)
                .padding(12)
                .background {
                    transactionItem.categoryColor
                }
                .clipShape(RoundedRectangle(cornerRadius: 16))

            VStack(alignment: .leading, spacing: 6) {
                if !transactionItem.title.isEmpty {
                    Text(transactionItem.title)
                        .textStyle(.rowLabel(color: ThemeProvider(theme).colors.textColors.primary.color, bold: true))
                }
                Text(transactionItem.description)
                    .textStyle(.fieldLabel(color: ThemeProvider(theme).colors.textColors.secondary.color))
            }

            Spacer()

            Text(transactionItem.amountValue)
                .textStyle(.rowLabel(color: ThemeProvider(theme).colors.textColors.primary.color, bold: true))

        }
    }

    private var noExpensesCard: some View {
        NoExpensesCardView()
            .frame(maxWidth: .infinity)
            .environment(viewModel)
    }
}
