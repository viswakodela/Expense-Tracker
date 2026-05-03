//
//  Date+Mock.swift
//  HomeFeature
//
//  Created by Viswa Kodela on 2026-05-03.
//

import Foundation

extension Date {

    // April 2 2026 mock date
    static var mockDateOfApril2nd: DateComponents {
        var components = DateComponents()
        components.month = 4 // April
        components.day = 2
        components.year = 2026
        return components
    }

    static var mockDateOfApril30th: DateComponents {
        var components = DateComponents()
        components.month = 4 // April
        components.day = 30
        components.year = 2026
        return components
    }

    static func mockRandomDate(from mockDateComponents: [DateComponents] = [Date.mockDateOfApril2nd, Date.mockDateOfApril30th]) -> Date {
        let component = mockDateComponents.randomElement() ?? Date.mockDateOfApril2nd
        let randomDate = Calendar.current.date(from: component) ?? .now
        return randomDate
    }
}
