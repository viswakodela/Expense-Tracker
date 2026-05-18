//
//  SearchModels.swift
//  ExpenseTrackerCore
//

import Foundation

/// Filters the repository can apply at the database level.
/// Note: `.largestSpend` is a sort-only case — it carries no predicate.
public enum SearchFilter: Equatable, Sendable {
    case thisMonth
    case overAmount(Double)
    case lastDays(Int)
    case largestSpend
    case category(ExpenseCategory)
}

/// Sort order applied after the database filter.
public enum SearchSortOrder: Equatable, Sendable {
    case date
    case amount
    case category
}
