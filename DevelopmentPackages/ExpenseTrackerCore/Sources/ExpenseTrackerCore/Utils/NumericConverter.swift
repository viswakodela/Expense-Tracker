//
//  NumericConverter.swift
//  ExpenseTrackerCore
//
//  Created by Viswa Kodela on 2026-04-30.
//

import MobileDesignSystem
import Foundation

/// A thread-safe utility for formatting numeric values into locale-aware strings.
///
/// Use the shared ``default`` instance for standard formatting, or create a new instance
/// when isolated formatting state is required.
///
/// ```swift
/// let formatted = NumericConverter.default.string(from: 1234.5)
/// // "1,234.5"
/// ```
public final class NumericConverter: Sendable {

    /// The shared default converter instance.
    public static let `default` = NumericConverter()

    private var numberFormatter: NumberFormatter {
        NumberFormatter.formatter(with: .decimal)
    }

    /// Formats a `Double` value into a locale-aware decimal string.
    ///
    /// Returns an empty string if `number` is `nil` or the formatter fails to produce output.
    ///
    /// - Parameters:
    ///   - number: The value to format. Passing `nil` returns an empty string.
    ///   - minDecimalPlaces: The minimum number of digits after the decimal point. Defaults to `0`.
    ///   - maxDecimalPlaces: The maximum number of digits after the decimal point. Defaults to `2`.
    ///   - roundingMode: The rounding rule applied when truncating fractional digits. Defaults to `.halfEven`.
    ///   - usesGroupSeparator: Whether to insert grouping separators (e.g. thousands commas). Defaults to `true`.
    /// - Returns: A formatted string representation of `number`, or `""` on failure.
    public func string(from number: Double?, minDecimalPlaces: Int = 0, maxDecimalPlaces: Int = 2, roundingMode: NumberFormatter.RoundingMode = .halfEven, usesGroupSeparator: Bool = true) -> String {
        guard let number = number else { return "" }
        let formatter = numberFormatter
        formatter.minimumFractionDigits = minDecimalPlaces
        formatter.maximumFractionDigits = maxDecimalPlaces
        formatter.roundingMode = roundingMode
        formatter.usesGroupingSeparator = usesGroupSeparator

        return formatter.string(from: NSNumber(value: number)) ?? ""
    }

    /// Parses a numeric `String` and re-formats it as a locale-aware decimal string.
    ///
    /// The input is parsed without grouping separators so raw numeric strings (e.g. `"1234.5"`)
    /// are accepted regardless of locale. Returns an empty string if the input cannot be parsed.
    ///
    /// - Parameters:
    ///   - numberString: A string representing a numeric value (e.g. `"1234.5"`).
    ///   - minDecimalPlaces: The minimum number of digits after the decimal point. Defaults to `0`.
    ///   - maxDecimalPlaces: The maximum number of digits after the decimal point. Defaults to `2`.
    ///   - roundingMode: The rounding rule applied when truncating fractional digits. Defaults to `.halfEven`.
    /// - Returns: A formatted string representation of the parsed number, or `""` if parsing fails.
    public func string(from numberString: String, minDecimalPlaces: Int = 0, maxDecimalPlaces: Int = 2, roundingMode: NumberFormatter.RoundingMode = .halfEven) -> String {
        let formatter = numberFormatter
        formatter.usesGroupingSeparator = false

        guard let number = formatter.number(from: numberString)?.doubleValue else { return "" }
        return string(from: number, minDecimalPlaces: minDecimalPlaces, maxDecimalPlaces: maxDecimalPlaces, roundingMode: roundingMode)
    }
}

extension NumberFormatter {
    class func formatter(with style: NumberFormatter.Style) -> NumberFormatter {
        let formatter: NumberFormatter = .init()
        formatter.numberStyle = style
        formatter.locale = .current
        return formatter
    }
}
