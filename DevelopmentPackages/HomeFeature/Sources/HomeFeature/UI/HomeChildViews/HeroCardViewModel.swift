import SwiftUI
import MobileDesignSystem
import ExpenseTrackerCore
import Utilities

@MainActor
@Observable
final class HeroCardViewModel {

    private var budget: BudgetMonthDomain?
    private let currencyConverter: CurrencyConverter
    private let numericConverter: NumericConverter
    private let dateConverter: DateConverter

    // Explicit stored state for animated fields
    private(set) var totalSpent: String = ""
    private(set) var percentageUsedText: String = ""
    private(set) var progressBarValue: Float = 0
    private(set) var progressBarColor: Color = .clear
    private(set) var overallLimit: String = ""
    private(set) var rollOverStatus: RollOverBudgetStatus = .none

    let cardTitle: String = LocalizedStrings.cardTitle

    var usedAmountOutOfAvailable: String { "\(totalSpent) of \(overallLimit)" }
    var budgetStatus: BudgetStatus? { budget?.budgetStatus }

    var overSpentAmountText: String {
        guard let amount = budget?.overSpentAmount else { return "" }
        return currencyConverter.string(from: amount, maxFractionDigits: 2)
    }

    var remainingAmountText: String {
        guard let amount = budget?.remaining, amount >= 0 else { return "" }
        return currencyConverter.string(from: amount, maxFractionDigits: 2)
    }

    var rollOverText: String? {
        let previousMonth: String = dateConverter.getPreviousMonthString(of: .now)
        switch rollOverStatus {
        case .negative(let value):
            return "\(currencyConverter.string(from: value)) from \(previousMonth)"
        case .positive(let value):
            return "+\(currencyConverter.string(from: value)) rolled over from \(previousMonth)"
        case .neutral:
            return "Nothing to roll over from \(previousMonth)"
        case .none:
            return nil
        }
    }

    init(currencyConverter: CurrencyConverter = .shared, dateConverter: DateConverter = .shared, numericConverter: NumericConverter = .default) {
        self.currencyConverter = currencyConverter
        self.dateConverter = dateConverter
        self.numericConverter = numericConverter
    }

    func update(with budget: BudgetMonthDomain?) {
        self.budget = budget
        guard let budget else { return }
        totalSpent = currencyConverter.string(from: budget.totalSpent, minFractionDigits: 0)
        let rounded = numericConverter.string(from: budget.percentageUsed * 100, minDecimalPlaces: .zero, maxDecimalPlaces: .zero)
        percentageUsedText = "\(rounded) %"
        progressBarValue = Float(min(1, budget.percentageUsed))
        overallLimit = currencyConverter.string(from: budget.limit, minFractionDigits: 0)
        rollOverStatus = budget.rollOverBudgetStatus
        progressBarColor = switch budget.budgetStatus {
        case .overBudget: ThemeProvider(.defaultTheme).colors.semanticColors.danger.color
        case .onTrack: ThemeProvider(.defaultTheme).colors.semanticColors.success.color
        case .nearLimit: ThemeProvider(.defaultTheme).colors.semanticColors.warning.color
        }
    }

    func rollOverBadgeColors(with theme: Theme) -> (foreground: Color?, background: Color?) {
        switch rollOverStatus {
        case .negative:
            let fg = ThemeProvider(theme).colors.semanticColors.warning.color
            return (fg, fg.opacity(0.2))
        case .positive:
            let fg = ThemeProvider(theme).colors.semanticColors.success.color
            return (fg, fg.opacity(0.2))
        case .neutral:
            let fg = ThemeProvider(theme).colors.textColors.onHeroFaint.color
            return (fg, ThemeProvider(theme).colors.backgroundColors.hero.color)
        default:
            return (nil, nil)
        }
    }
}

private extension HeroCardViewModel {
    struct LocalizedStrings {
        static let cardTitle = "Total spent this month"
    }
}
