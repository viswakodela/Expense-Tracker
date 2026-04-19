//
//  Item.swift
//  Expense Tracker
//
//  Created by Viswa Kodela on 2026-04-19.
//

import Foundation
import SwiftData

@Model
final class Item {
    var timestamp: Date
    
    init(timestamp: Date) {
        self.timestamp = timestamp
    }
}
