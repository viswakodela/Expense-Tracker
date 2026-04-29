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
    
    // TODO: Needs to move this into the main app?
//    public var color: String {
//        switch self {
//        case .onTrack: return "Semantic-Success"
//        case .nearLimit: return "Semantic-Warning"
//        case .overBudget: return "Semantic-Danger"
//        }
//    }
    
    public var label: String {
        switch self {
        case .onTrack: return "On track"
        case .nearLimit: return "Near limit"
        case .overBudget: return "Over budget"
        }
    }
}
