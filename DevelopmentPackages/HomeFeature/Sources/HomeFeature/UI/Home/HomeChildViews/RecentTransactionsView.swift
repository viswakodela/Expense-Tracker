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
        CardBase(elevation: .low, style: .surface, padding: .init(top: 8, leading: 0, bottom: 8, trailing: 0)) {
            VStack{
                ForEach(viewModel.rows) { transactionItem in
                    Button {
                        
                    } label: {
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
                        .padding(.vertical, 8)
                        .padding(.horizontal, 20)
                    }
                    if transactionItem.id != viewModel.rows.last?.id {
                        Divider()
                    }
                }
            }
        }
    }
}

import Utilities

@Observable
final class RecentTransactionsViewModel {

    private var budgetMonthDomain: BudgetMonthDomain?
    private var monthlyBudgetRepo: BudgetMonthRepositoryType?
    private let calendar: Calendar
    private let dateConverter: DateConverter
    private let currencyConverter: CurrencyConverter
    private(set) var rows: [TransactionRowItem] = []
    private var isViewAppeared: Bool = false

    struct TransactionRowItem: Identifiable, Sendable {
        let id: UUID
        let title: String
        let description: String
        let amountValue: String
        let categoryEmoji: String
        let categoryColor: Color

        init(id: UUID = .init(), title: String, description: String, amountValue: String, categoryEmoji: String, categoryColor: Color) {
            self.id = id
            self.title = title
            self.description = description
            self.amountValue = amountValue
            self.categoryEmoji = categoryEmoji
            self.categoryColor = categoryColor
        }
    }

    init(budgetMonthDomain: BudgetMonthDomain?, dateConverter: DateConverter = .shared, currencyConverter: CurrencyConverter = .shared, calendar: Calendar = .current) {
        self.budgetMonthDomain = budgetMonthDomain
        self.dateConverter = dateConverter
        self.currencyConverter = currencyConverter
        self.calendar = calendar
    }

    func updateData(with budgetDomain: BudgetMonthDomain?) {
        self.budgetMonthDomain = budgetDomain
        rows = fetchLatestTransactions(upTo: 5)
    }

    // TODO:Is it ideal to fetch the Expenses with Sorting?
    private func fetchLatestTransactions(upTo count: Int, dateConverter: DateConverter = .shared) -> [TransactionRowItem] {
        return budgetMonthDomain?.expenses.sorted(by: { $0.date > $1.date }).prefix(count).map {
            let amount: String = currencyConverter.string(from: $0.amount)
            let dateString: String = dateConverter.shortMonthAndDate(from: $0.date)
            let description: String = $0.category.rawValue + " - " + dateString
            return TransactionRowItem(title: $0.notes ?? "-", description: description, amountValue: amount, categoryEmoji: $0.category.emoji, categoryColor: $0.category.backgroundColor)
        } ?? []
    }
}

extension HomeViewModel {
    typealias TransactionRowItem = RecentTransactionsViewModel.TransactionRowItem
}
