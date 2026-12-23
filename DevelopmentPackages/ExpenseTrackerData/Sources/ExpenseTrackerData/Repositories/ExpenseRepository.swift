//
//  ExpenseRepository.swift
//  ExpenseTrackerData
//
//  Created by Viswa Kodela on 2026-04-28.
//

import Foundation
import SwiftData
import ExpenseTrackerCore

@ModelActor
public actor ExpenseRepository: ExpenseRepositoryType {

    public func fetchExpenses(month: Int, year: Int, sortOption: ExpenseSortOption, fetchLimit: Int?) async throws -> [ExpenseDomain] {
        let sortDescriptor: SortDescriptor<ExpenseRecord> = switch sortOption {
        case .dateAscending: SortDescriptor(\ExpenseRecord.date, order: .forward)
        case .dateDescending: SortDescriptor(\ExpenseRecord.date, order: .reverse)
        case .amountAscending: SortDescriptor(\ExpenseRecord.amount, order: .forward)
        case .amountDescending: SortDescriptor(\ExpenseRecord.amount, order: .reverse)
        }
        var descriptor = FetchDescriptor<ExpenseRecord>(
            predicate: #Predicate {
                $0.budgetMonth?.month == month
                && $0.budgetMonth?.year == year
            },
            sortBy: [sortDescriptor]
        )
        descriptor.fetchLimit = fetchLimit
        return try modelContext.fetch(descriptor).map { $0.toDomain() }
    }

    /// Fetches expenses that are not linked to any `BudgetMonthRecord` but fall within the calendar month of the given date.
    /// - Parameter date: Any date within the target month; the function derives the month boundary automatically.
    /// - Returns: An array of `ExpenseDomain` objects with no associated budget month in that period.
    /// - Throws: A SwiftData error if the fetch fails, or if the end-of-month date cannot be computed.
    public func fetchOrphanedExpenses(between startDate: Date, and endDate: Date, sortOption: ExpenseSortOption, fetchLimit: Int?) async throws -> [ExpenseDomain] {
        let sortDescriptor: SortDescriptor<ExpenseRecord> = switch sortOption {
        case .dateAscending: SortDescriptor(\ExpenseRecord.date, order: .forward)
        case .dateDescending: SortDescriptor(\ExpenseRecord.date, order: .reverse)
        case .amountAscending: SortDescriptor(\ExpenseRecord.amount, order: .forward)
        case .amountDescending: SortDescriptor(\ExpenseRecord.amount, order: .reverse)
        }
        let descriptor: FetchDescriptor<ExpenseRecord> = FetchDescriptor<ExpenseRecord>(
            predicate: #Predicate {
                $0.budgetMonth == nil
                && $0.date >= startDate
                && $0.date < endDate
            },
            sortBy: [sortDescriptor]
        )
        return try modelContext.fetch(descriptor).map { $0.toDomain() }
    }

    /// Adds a new expense and links it to the existing budget month for the given month and year, if one exists.
    ///
    /// If no budget month record with a set limit is found, the expense is still persisted but remains unlinked.
    /// - Parameters:
    ///   - expense: The domain model representing the expense to add.
    ///   - month: The calendar month (1–12) the expense belongs to.
    ///   - year: The four-digit calendar year the expense belongs to.
    /// - Returns: The persisted `ExpenseDomain` with any storage-assigned identifiers applied.
    /// - Throws: A SwiftData error if the insert or save fails.
    @discardableResult
    public func addExpense(_ expense: ExpenseDomain, month: Int, year: Int) async throws -> ExpenseDomain {
        let budgetMonth: BudgetMonthRecord? = try fetchMonthlyBudgetView(for: month, and: year)
        let record: ExpenseRecord = .init(from: expense)
        if let budgetMonth {
            budgetMonth.expenses.append(record)
        }
        modelContext.insert(record)
        try modelContext.save()
        return record.toDomain()
    }

    /// Updates an existing expense record with the values from the given domain model.
    /// - Parameter expense: The domain model containing updated values; matched to the stored record via its `id`.
    /// - Throws: `RepositoryError.notFound` if no record with the matching ID exists, or a SwiftData error if the save fails.
    public func updateExpense(_ expense: ExpenseDomain) async throws {
        let expenseID = expense.id
        let descriptor: FetchDescriptor<ExpenseRecord> = .init(predicate: #Predicate { $0.stableID == expenseID })
        guard let record: ExpenseRecord = try modelContext.fetch(descriptor).first else {
            throw RepositoryError.notFound(id: expense.id)
        }
        record.apply(from: expense)
        try modelContext.save()
    }

    /// Deletes the expense with the given ID from the store.
    /// - Parameter id: The stable UUID of the expense to delete.
    /// - Throws: `RepositoryError.notFound` if no matching record exists, or a SwiftData error if the delete or save fails.
    public func deleteExpense(id: UUID) async throws {
        let descriptor: FetchDescriptor<ExpenseRecord> = FetchDescriptor(predicate: #Predicate { $0.stableID == id })
        guard let record = try modelContext.fetch(descriptor).first else {
            throw RepositoryError.notFound(id: id)
        }
        modelContext.delete(record)
        try modelContext.save()
    }

    /// Deletes all provided orphaned expenses from the store in a single save operation.
    /// - Parameter orphanedExpenses: The domain models representing unlinked expenses to delete.
    /// - Throws: A SwiftData error if the delete or save fails.
    public func deleteAllOrphanedExpenses(_ orphanedExpenses: [ExpenseDomain]) async throws {
        for id in orphanedExpenses.map(\.id) {
            let descriptor: FetchDescriptor<ExpenseRecord> = FetchDescriptor(predicate: #Predicate { $0.stableID == id })
            if let record = try modelContext.fetch(descriptor).first {
                modelContext.delete(record)
            }
        }
        try modelContext.save()
    }

    public func fetchDueRecurringExpenses(before date: Date) async throws -> [ExpenseDomain] {
        let descriptor = FetchDescriptor<ExpenseRecord>(
            predicate: #Predicate { $0.recurringIsActive && $0.recurringFrequencyRaw != nil }
        )
        return try modelContext.fetch(descriptor)
            .filter { ($0.nextOccurrenceDate ?? .distantFuture) <= date }
            .map { $0.toDomain() }
    }

    public func updateNextOccurrence(id: UUID, to nextDate: Date) async throws {
        let descriptor = FetchDescriptor<ExpenseRecord>(predicate: #Predicate { $0.stableID == id })
        guard let record = try modelContext.fetch(descriptor).first else {
            throw RepositoryError.notFound(id: id)
        }
        record.nextOccurrenceDate = nextDate
        try modelContext.save()
    }

    public func deactivateRecurring(id: UUID) async throws {
        let descriptor = FetchDescriptor<ExpenseRecord>(predicate: #Predicate { $0.stableID == id })
        guard let record = try modelContext.fetch(descriptor).first else {
            throw RepositoryError.notFound(id: id)
        }
        record.recurringIsActive = false
        try modelContext.save()
    }

    public func searchExpenses(
        filter: SearchFilter?,
        sortOrder: SearchSortOrder,
        fetchLimit: Int,
        fetchOffset: Int
    ) async throws -> [ExpenseDomain] {
        var descriptor = FetchDescriptor<ExpenseRecord>(
            predicate: makePredicate(for: filter),
            sortBy: [makeSortDescriptor(for: sortOrder)]
        )
        descriptor.fetchLimit = fetchLimit
        descriptor.fetchOffset = fetchOffset
        return try modelContext.fetch(descriptor).map { $0.toDomain() }
    }

    // MARK: - Search helpers

    /// Builds a SwiftData predicate from a `SearchFilter`.
    /// Returns `nil` for cases that carry no predicate (`.largestSpend`, `nil`).
    private func makePredicate(for filter: SearchFilter?) -> Predicate<ExpenseRecord>? {
        let now: Date = .now
        switch filter {
        case .thisMonth:
            let components = Calendar.current.dateComponents([.year, .month], from: now)
            if let start: Date = Calendar.current.date(from: components),
               let end: Date = Calendar.current.date(byAdding: DateComponents(month: 1), to: start) {
                return #Predicate<ExpenseRecord> { $0.date >= start && $0.date < end }
            }
            return nil
        case .overAmount(let threshold):
            return #Predicate<ExpenseRecord> { $0.amount >= threshold }

        case .lastDays(let days):
            if let cutoff = Calendar.current.date(byAdding: .day, value: -days, to: now) {
                return #Predicate<ExpenseRecord> { $0.date >= cutoff }
            }
            return nil
        case .category(let cat):
            let rawValue = cat.rawValue
            return #Predicate<ExpenseRecord> { $0.category == rawValue }
        case .largestSpend, nil:
            return nil
        }
    }

    private func makeSortDescriptor(for sortOrder: SearchSortOrder) -> SortDescriptor<ExpenseRecord> {
        switch sortOrder {
        case .date: SortDescriptor(\ExpenseRecord.date, order: .reverse)
        case .amount: SortDescriptor(\ExpenseRecord.amount, order: .reverse)
        case .category: SortDescriptor(\ExpenseRecord.category, order: .forward)
        }
    }

    /// Returns the `BudgetMonthRecord` for the given month and year, only if it has a spending limit set.
    /// - Parameters:
    ///   - month: The calendar month (1–12) to look up.
    ///   - year: The four-digit calendar year to look up.
    /// - Returns: The matching `BudgetMonthRecord`, or `nil` if none exists or none has a limit.
    /// - Throws: A SwiftData error if the fetch fails.
    private func fetchMonthlyBudgetView(
        for month: Int,
        and year: Int
    ) throws -> BudgetMonthRecord? {
        let descriptor = FetchDescriptor<BudgetMonthRecord>(
            predicate: #Predicate { $0.month == month && $0.year == year && $0.limit != nil }
        )
        if let existing = try modelContext.fetch(descriptor).first {
            return existing
        }
        return nil
    }
}

public enum RepositoryError: Error {
    case notFound(id: UUID)
}
