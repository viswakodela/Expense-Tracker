//
//  RecentTransactionsViewModel.swift
//  HomeFeature
//
//  Created by Viswa Kodela on 2026-05-06.
//

import SwiftUI
import Utilities
import ExpenseTrackerCore
import MobileDesignSystem

@MainActor
@Observable
final class RecentTransactionsViewModel {

    private var expenseMonthRepo: ExpenseRepositoryType?
    private let calendar: Calendar
    private let dateConverter: DateConverter
    private let currencyConverter: CurrencyConverter
    private(set) var rows: [TransactionRowItem] = []
    private var isViewAppeared: Bool = false
    var hasNoExpenses: Bool { rows.isEmpty }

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

    init(dateConverter: DateConverter = .shared, currencyConverter: CurrencyConverter = .shared, calendar: Calendar = .current) {
        self.dateConverter = dateConverter
        self.currencyConverter = currencyConverter
        self.calendar = calendar
    }

    func updateData(with expenseMonthRepo: ExpenseRepositoryType?) async {
        self.expenseMonthRepo = expenseMonthRepo
        rows = await fetchLatestTransactions(upTo: 5)
    }

    private func fetchLatestTransactions(upTo count: Int, dateConverter: DateConverter = .shared) async -> [TransactionRowItem] {
        let month: Int = dateConverter.month(from: .now)
        let year: Int = dateConverter.year(from: .now)
        do {
            // Fetch expenses if they fetched expenses are empty then check Orphaned expenses to display.
            // If there no expenses at all the show No expenses card.
            var sortedExpenses: [ExpenseDomain] = try await expenseMonthRepo?.fetchExpenses(month: month, year: year, sortOption: .dateDescending, fetchLimit: count) ?? []
            if sortedExpenses.isEmpty {
                let date: Date = .now
                let startDate = dateConverter.startOfMonth(for: date)
                let endDate = dateConverter.endOfMonth(for: date)
                sortedExpenses = try await expenseMonthRepo?.fetchOrphanedExpenses(between: startDate, and: endDate, sortOption: .dateDescending, fetchLimit: 5) ?? []
            }
            return sortedExpenses.map {
                let amount: String = currencyConverter.string(from: $0.amount)
                let dateString: String = createDescription(from: $0.date)
                let description: String = $0.category.rawValue + " • " + dateString
                return TransactionRowItem(
                    title: $0.merchantName,
                    description: description,
                    amountValue: amount,
                    categoryEmoji: $0.category.emoji,
                    categoryColor: $0.category.backgroundColor
                )
            }
        } catch {
            print("Error fetching expenses: \(error)")
            return []
        }
    }

    private func createDescription(from date: Date) -> String {

        if calendar.isDateInToday(date) {
            return "Today"
        }

        if calendar.isDateInYesterday(date) {
            return "Yesterday"
        }

        let daysDifference: Int = calendar.dateComponents(
            [.day],
            from: calendar.startOfDay(for: date),
            to: calendar.startOfDay(for: Date())
        ).day ?? 0

        if daysDifference > 7 {
            return dateConverter.shortMonthAndDate(from: date)
        }

        if !dateConverter.isInCurrentYear(date) {
            return dateConverter.shortMonthShortDateFullYear(from: date)
        }

        return dateConverter.day(from: date)
    }
}
