//
//  DateFormatter.swift
//  Utilities
//
//  Created by Viswa Kodela on 2026-05-04.
//

import Foundation

public final class DateConverter: Sendable {
    public static let shared = DateConverter()

    private let dateFormatter: DateFormatter = .formatter()

    private init() {}

    public func string(
        from date: Date,
        dateStyle: DateFormatter.Style,
        timeStyle: DateFormatter.Style = .none,
        timeZone: TimeZone = .current,
        localeIdentifier: Locale = .current
    ) -> String {
        dateFormatter.dateStyle = dateStyle
        dateFormatter.timeStyle = timeStyle
        dateFormatter.timeZone = timeZone
        dateFormatter.locale = Locale(identifier: localeIdentifier.identifier)
        return dateFormatter.string(from: date)
    }

    public func fullMonth(from date: Date) -> AttributedString {
        date.formatted(.dateTime.attributedStyle.month(.abbreviated))
    }

    public func shortMonthAndDate(from date: Date) -> String {
        date.formatted(.dateTime.month(.abbreviated).day(.defaultDigits))
    }

    public func shortMonthDateYear(from date: Date) -> String {
        date.formatted(.dateTime.month(.abbreviated).day(.defaultDigits).year())
    }
}

extension DateFormatter {
    public static func formatter() -> DateFormatter {
        return .init()
    }
}

