//
//  Calendar+Ext.swift
//  Utilities
//
//  Created by Viswa Kodela on 2026-05-02.
//

import Foundation

public extension Calendar {

    // MARK: - Day Counts

    /// Number of days that have elapsed so far in the month containing `date`.
    /// e.g. if today is Apr 10, returns 10.
    func daysPassed(in date: Date) -> Int {
        component(.day, from: date)
    }

    /// Number of days remaining after `date` in its month (not including `date`).
    /// e.g. if today is Apr 10 in a 30-day month, returns 20.
    func daysRemaining(in date: Date) -> Int {
        let total: Int = totalDays(in: date)
        guard total > 0 else {
            return 0
        }
        return total - component(.day, from: date)
    }

    /// Total number of days in the month containing `date`.
    func totalDays(in date: Date) -> Int {
        range(of: .day, in: .month, for: date)?.count ?? 0
    }

    func day(from date: Date) -> Int {
        component(.day, from: date)
    }

    func month(from date: Date) -> Int {
        component(.month, from: date)
    }

    func previousMonth(from date: Date) -> Int? {
        // Subtract 1 month
        guard let previousDate = self.date(bySetting: .month, value: -1, of: date) else {
            return nil
        }

        // Extract month component (1...12)
        return component(.month, from: previousDate)
    }

    func previousMonth(fromDate date: Date, dateStyle: Date.FormatStyle.DateStyle = .abbreviated, timeStyle: Date.FormatStyle.TimeStyle = .omitted) -> String? {
        guard let safeDate = Calendar.current.date(bySettingHour: 12, minute: 0, second: 0, of: date),
              let previousDate = Calendar.current.date(byAdding: .month, value: -1, to: safeDate) else {
            return nil
        }
        return previousDate.formatted(date: dateStyle, time: timeStyle)
    }

    func year(from date: Date) -> Int {
        component(.year, from: date)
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
        return dateInterval(of: .month, for: date)?.start ?? .now
    }

    /// The last moment of the last day of the month containing `date`.
    func endOfMonth(for date: Date) -> Date {
        return dateInterval(of: .month, for: date)?.end ?? .now
    }

    // MARK: - Comparisons

    /// Returns `true` when `date` falls within the current calendar month.
    func isInCurrentMonth(_ date: Date) -> Bool {
        isDate(date, equalTo: .now, toGranularity: .month)
    }

    /// Returns `true` when both dates belong to the same calendar month and year.
    func isSameMonth(_ lhs: Date, _ rhs: Date) -> Bool {
        isDate(lhs, equalTo: rhs, toGranularity: .month)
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
