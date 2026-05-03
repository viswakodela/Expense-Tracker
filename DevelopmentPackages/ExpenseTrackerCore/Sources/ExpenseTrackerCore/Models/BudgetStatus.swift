//
//  BudgetStatus.swift
//  ExpenseTrackerCore
//
//  Created by Viswa Kodela on 2026-04-28.
//

public enum BudgetStatus: Sendable {
    case onTrack        // < 85%  → Semantic-Success  "On track"
    case nearLimit      // 85–99% → Semantic-Warning  "Near limit"
    case overBudget     // ≥ 100% → Semantic-Danger   "Over budget"
    
    public var label: String {
        switch self {
        case .onTrack: return "On track"
        case .nearLimit: return "Near limit"
        case .overBudget: return "Over budget"
        }
    }
}

public enum RollOverBudgetStatus: Sendable, Identifiable, Equatable {
    public var id: String {
        switch self {
        case .positive: return "positive"
        case .negative: return "negative"
        case .neutral: return "neutral"
        case .none: return "none"
        }
    }

    case positive(_ value: Double)
    case negative(_ value: Double)
    case neutral
    case none
}
