//
//  RecurringExpenseProcessingService.swift
//  ExpenseTrackerData
//
//  Created by Viswa Kodela on 2026-05-07.
//

import Foundation
import ExpenseTrackerCore
import Utilities

/// Runs on every app foreground — creates expense records for all overdue recurring schedules
/// and advances each template's `nextOccurrenceDate` to the next future date.
public struct RecurringExpenseProcessingService: Sendable {

    private let expensesRepo: any ExpenseRepositoryType

    public init(expensesRepo: any ExpenseRepositoryType) {
        self.expensesRepo = expensesRepo
    }

    public func processDueExpenses(dateConverter: DateConverter = .shared) async {
        do {
            let dueTemplates: [ExpenseDomain] = try await expensesRepo.fetchDueRecurringExpenses(before: .now)
            for template in dueTemplates {
                guard let frequency: RecurringFrequency = template.recurringFrequency else { continue }
                var nextDate: Date = template.nextOccurrenceDate ?? .now
                while nextDate <= .now {
                    let occurrence: ExpenseDomain = .init(
                        amount: template.amount,
                        date: nextDate,
                        category: template.category,
                        merchantName: template.merchantName,
                        notes: template.notes
                    )
                    let month: Int = dateConverter.month(from: nextDate)
                    let year: Int = dateConverter.year(from: nextDate)
                    try await expensesRepo.addExpense(occurrence, month: month, year: year)
                    nextDate = frequency.nextDate(after: nextDate)
                }
                try await expensesRepo.updateNextOccurrence(id: template.id, to: nextDate)
            }
        } catch {
            print("[RecurringExpenseProcessingService] \(error)")
        }
    }
}
