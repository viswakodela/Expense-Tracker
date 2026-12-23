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
    let calendar: Calendar

    private init(calendar: Calendar = .current) {
        self.calendar = calendar
    }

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

    public func shortMonthShortDateFullYear(from date: Date) -> String {
        date.formatted(.dateTime.month(.abbreviated).day(.defaultDigits).year(.defaultDigits))
    }

    public func day(from date: Date) -> String {
        date.formatted(.dateTime.weekday(.wide))
    }

    public func isInCurrentYear(_ date: Date) -> Bool {
        calendar.component(.year, from: date) == Calendar.current.component(.year, from: Date())
    }
}

public extension DateConverter {

    // MARK: - Day Counts

    /// Number of days that have elapsed so far in the month containing `date`.
    /// e.g. if today is Apr 10, returns 10.
    func daysPassed(in date: Date) -> Int {
        calendar.component(.day, from: date)
    }

    /// Number of days remaining after `date` in its month (not including `date`).
    /// e.g. if today is Apr 10 in a 30-day month, returns 20.
    func daysRemaining(in date: Date) -> Int {
        let total: Int = totalDays(in: date)
        guard total > 0 else {
            return 0
        }
        return total - calendar.component(.day, from: date)
    }

    /// Total number of days in the month containing `date`.
    func totalDays(in date: Date) -> Int {
        calendar.range(of: .day, in: .month, for: date)?.count ?? 0
    }

    func integerDay(from date: Date) -> Int {
        calendar.component(.day, from: date)
    }

    func month(from date: Date) -> Int {
        calendar.component(.month, from: date)
    }

    func previousMonth(from date: Date) -> Int? {
        // Subtract 1 month
        guard let previousDate = calendar.date(bySetting: .month, value: -1, of: date) else {
            return nil
        }

        // Extract month component (1...12)
        return calendar.component(.month, from: previousDate)
    }

    func getPreviousMonthString(of date: Date) -> String {
        // Subtract 1 month
        guard let previousMonthDate = calendar.date(byAdding: .month, value: -1, to: date) else {
            return ""
        }
        return previousMonthDate.formatted(.dateTime.month(.wide))
    }

    /// Returns a new date by adding a calendar component value to an existing date.
    ///
    /// Falls back to `.now` if the calendar cannot compute the result.
    ///
    /// - Parameters:
    ///   - components: The calendar component to add (e.g. `.day`, `.month`, `.year`).
    ///   - value: The amount to add. Use a negative value to subtract.
    ///   - date: The base date to add the component to.
    /// - Returns: A new `Date` offset by the specified component and value, or `.now` if the calculation fails.
    ///
    /// - Example:
    /// ```swift
    /// // 7 days from today
    /// let nextWeek = DateConverter.shared.createDate(byAdding: .day, value: 7, to: .now)
    ///
    /// // 1 month ago
    /// let lastMonth = DateConverter.shared.createDate(byAdding: .month, value: -1, to: .now)
    /// ```
    func createDate(byAdding component: Calendar.Component, value: Int, to date: Date) -> Date {
        calendar.date(byAdding: component, value: value, to: date) ?? .now
    }

    func year(from date: Date) -> Int {
        calendar.component(.year, from: date)
    }

    // MARK: - Fraction / Progress

    /// Fraction of the month elapsed as a value in `0.0 ... 1.0`.
    /// Useful for drawing a progress bar or projecting end-of-month spend.
    func monthElapsedFraction(for date: Date) -> Double {
        let total: Int = totalDays(in: date)
        guard total > 0 else {
            return 0
        }
        return Double(daysPassed(in: date)) / Double(total)
    }

    // MARK: - Boundary Dates

    /// The first moment of the first day of the month containing `date`.
    func startOfMonth(for date: Date) -> Date {
        return calendar.dateInterval(of: .month, for: date)?.start ?? .now
    }

    func starOfYear(of date: Date) -> Date {
        return calendar.dateInterval(of: .year, for: date)?.start ?? .now
    }

    /// The last moment of the last day of the month containing `date`.
    func endOfMonth(for date: Date) -> Date {
        return calendar.dateInterval(of: .month, for: date)?.end ?? .now
    }

    // MARK: - Comparisons

    /// Returns `true` when `date` falls within the current calendar month.
    func isInCurrentMonth(_ date: Date) -> Bool {
        calendar.isDate(date, equalTo: .now, toGranularity: .month)
    }

    /// Returns `true` when both dates belong to the same calendar month and year.
    func isSameMonth(_ lhs: Date, _ rhs: Date) -> Bool {
        calendar.isDate(lhs, equalTo: rhs, toGranularity: .month)
    }

    // MARK: - Projection

    /// Projects total spend for the full month given `amountSpent` so far on `date`.
    /// Returns `nil` when no days have passed yet (avoids divide-by-zero).
    func projectedMonthlySpend(amountSpent: Double, on date: Date) -> Double? {
        let passed: Int = daysPassed(in: date)
        guard passed > 0 else {
            return nil
        }
        let total: Int = totalDays(in: date)
        return (amountSpent / Double(passed)) * Double(total)
    }
}

extension DateFormatter {
    public static func formatter() -> DateFormatter {
        return .init()
    }
}

