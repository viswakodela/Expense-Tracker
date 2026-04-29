//
//  ExpenseCategory.swift
//  ExpenseTrackerCore
//
//  Created by Viswa Kodela on 2026-04-28.
//

public enum ExpenseCategory: String, CaseIterable, Sendable {
    case food = "Food"
    case transport = "Transport"
    case health = "Health"
    case entertainment = "Entertainment"
    case housing = "Housing"
    case other = "Other"
}
