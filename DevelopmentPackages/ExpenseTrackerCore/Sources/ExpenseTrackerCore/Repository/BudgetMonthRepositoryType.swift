//
//  BudgetMonthRepository.swift
//  ExpenseTrackerCore
//
//  Created by Viswa Kodela on 2026-04-28.
//

import Foundation

/// Defines the contract for reading and writing monthly budget records.
///
/// Conforming types are responsible for persisting `BudgetMonthDomain` values
/// and must be safe to use from any concurrency context (`Sendable`).
public protocol BudgetMonthRepositoryType: Sendable {

    /// Persists a new budget month record and returns the saved value.
    ///
    /// Use this method to insert a fully constructed `BudgetMonthDomain` into the
    /// persistence layer. The return value can be discarded when the caller does not need the saved copy.
    ///
    /// - Parameter budgetMonthDomain: The budget month to persist.
    /// - Returns: The mapped `BudgetMonthDomain`.
    /// - Throws: A persistence error if the write fails.
    @discardableResult
    func addBudgetMonth(_ budgetMonthDomain: BudgetMonthDomain) async throws -> BudgetMonthDomain

    /// Returns the budget month record for the given month and year, creating one if it does not exist.
    ///
    /// - Parameters:
    ///   - month: The calendar month (1–12).
    ///   - year: The four-digit calendar year.
    /// - Returns: The existing or newly created `BudgetMonthDomain`.
    /// - Throws: A persistence error if the fetch or creation fails.
    func fetchBudgetFor(month: Int, year: Int) async throws -> BudgetMonthDomain?

    /// Returns all months that contain at least one expense, ordered chronologically.
    ///
    /// Intended for use by the Analytics feature to populate historical summaries.
    ///
    /// - Returns: An array of `BudgetMonthDomain` values, or an empty array if none exist.
    /// - Throws: A persistence error if the fetch fails.
    func fetchAllMonths(sortOrder: SortOrder) async throws -> [BudgetMonthDomain]

    /// Creates a new budget month for the given month and year, carrying forward any unspent/oversepen balance from the previous month.
    ///
    /// Call this when the calendar month advances and the user has rollover enabled. The returned record
    /// reflects the new month's starting balance, which includes any surplus carried over from `oldMonth`.
    ///
    /// - Parameters:
    ///   - oldMonth: The budget month whose unspent balance should be rolled over.
    ///   - newMonth: The target calendar month (1–12).
    ///   - year: The four-digit calendar year for the new month.
    /// - Returns: The newly created `BudgetMonthDomain` for the target month.
    /// - Throws: A persistence error if the creation or rollover calculation fails.
    @discardableResult
    func rollOver(currentMonth oldMonth: BudgetMonthDomain, to newMonth: Int, and year: Int) async throws -> BudgetMonthDomain

    /// Sets or removes the spending limit for the specified month.
    ///
    /// Passing `nil` removes any previously set limit, leaving the month without a cap.
    ///
    /// - Parameters:
    ///   - limit: The new budget limit, or `nil` to remove it.
    ///   - month: The calendar month (1–12).
    ///   - year: The four-digit calendar year.
    /// - Throws: A persistence error if the update fails.
    func updateBudgetMonth(with budgetMonth: BudgetMonthDomain) async throws

    /// Enables or disables budget rollover for the specified month.
    ///
    /// When rollover is enabled, any unspent budget from the previous month
    /// is carried forward into this month's available balance.
    ///
    /// - Parameters:
    ///   - enabled: `true` to enable rollover, `false` to disable it.
    ///   - month: The calendar month (1–12).
    ///   - year: The four-digit calendar year.
    /// - Throws: A persistence error if the update fails.
    func updateRollover(_ enabled: Bool, month: Int, year: Int) async throws
}
