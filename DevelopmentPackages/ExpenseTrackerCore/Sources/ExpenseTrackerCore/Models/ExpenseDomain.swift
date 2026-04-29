//
//  ExpenseDomain.swift
//  ExpenseTrackerCore
//
//  Created by Viswa Kodela on 2026-04-28.
//

import Foundation

public struct ExpenseDomain: Identifiable, Sendable, Hashable {
    public let id: UUID
    public var amount: Double
    public var date: Date
    public var category: ExpenseCategory
    public var notes: String
    
    public init(
        id: UUID = .init(),
        amount: Double,
        date: Date = .now,
        category: ExpenseCategory,
        notes: String = ""
    ) {
        self.id = id
        self.amount = amount
        self.date = date
        self.category = category
        self.notes = notes
    }
}

