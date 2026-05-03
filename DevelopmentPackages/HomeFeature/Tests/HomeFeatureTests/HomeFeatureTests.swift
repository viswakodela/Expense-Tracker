import Testing
import ExpenseTrackerCore
import Foundation
@testable import HomeFeature

@MainActor
struct HomeViewModelTests {
    private var sut: HomeViewModel!

    @Test
    mutating func testHomeWithNoExpensesAndNoBudgetMonth() async {
        let mockExpenseRepo: ExpenseRepositoryType = MockExpenseRepository(variation: .noExpenses)
        let mockBudgetMonthRepo: BudgetMonthRepositoryType = MockMonthlyBudgetRepository(variation: .noBudgetMonthAvailable)
        sut = HomeViewModel()
        sut.initializeDependencies(.init(expensesRepository: mockExpenseRepo, budgetMonthRepository: mockBudgetMonthRepo))
        await sut.onViewAppear()
        #expect(sut.budgetStatus == .none)
        #expect(sut.budgetStatusCardTitle == "")
        #expect(sut.cardInfoModels.count == 2)
        #expect(sut.cardInfoModels[0].title == "Spent so far")
        #expect(sut.cardInfoModels[0].content == "$0")
        #expect(sut.cardInfoModels[0].subtitle == "No limit set")
        #expect(sut.cardInfoModels[1].title == "Avg. per day")
        #expect(sut.cardInfoModels[1].content == "$0")
        let days = Calendar.current.daysRemaining(in: .now)
        #expect(sut.cardInfoModels[1].subtitle == "\(days) days left")
        #expect(sut.heroBudgetModel == nil)
        #expect(sut.hasMonthlyBudgetToPresent == false)
    }

    @Test
    mutating func testHomeWithNoExpensesAndHasBudgetMonth() async {
        let mockExpenseRepo: ExpenseRepositoryType = MockExpenseRepository(variation: .noExpenses)
        let mockBudgetMonthRepo: BudgetMonthRepositoryType = MockMonthlyBudgetRepository(variation: .budgetMonthAvailable)
        sut = HomeViewModel()
        sut.initializeDependencies(.init(expensesRepository: mockExpenseRepo, budgetMonthRepository: mockBudgetMonthRepo))
        await sut.onViewAppear()
        #expect(sut.budgetStatus == .onTrack)
        #expect(sut.budgetStatusCardTitle == "Remaining")
        #expect(sut.hasMonthlyBudgetToPresent == true)
        #expect(sut.cardInfoModels.count == 2)
        #expect(sut.heroBudgetModel != nil)
        #expect(sut.heroBudgetModel?.progressBarValue == .zero)
        #expect(sut.heroBudgetModel?.totalSpent == "$0")
        #expect(sut.heroBudgetModel?.overallLimit == "$2,000")
        #expect(sut.heroBudgetModel?.percentageUsedText == "0 %")
        #expect(sut.heroBudgetModel?.cardTitle == "Total spent this month")
    }

    @Test
    mutating func testHomeWithOrphanedExpensesAndNoBudgetMonth() async {
        let mockExpenseRepo: ExpenseRepositoryType = MockExpenseRepository(variation: .onlyOrphanedExpenses)
        let mockBudgetMonthRepo: BudgetMonthRepositoryType = MockMonthlyBudgetRepository(variation: .noBudgetMonthAvailable)
        sut = HomeViewModel()
        sut.initializeDependencies(.init(expensesRepository: mockExpenseRepo, budgetMonthRepository: mockBudgetMonthRepo))
        await sut.onViewAppear()
        #expect(sut.budgetStatus == .none)
        #expect(sut.budgetStatusCardTitle == "")
        #expect(sut.hasMonthlyBudgetToPresent == false)
        #expect(sut.cardInfoModels.count == 2)
        #expect(sut.cardInfoModels[0].title == "Spent so far")
        #expect(sut.cardInfoModels[0].content == "$15")
        #expect(sut.cardInfoModels[0].subtitle == "No limit set")
        #expect(sut.cardInfoModels[1].title == "Avg. per day")
        /*#expect(sut.cardInfoModels[1].content == "$8")*/
        let days = Calendar.current.daysRemaining(in: .now)
        #expect(sut.cardInfoModels[1].subtitle == "\(days) days left")
        #expect(sut.heroBudgetModel == nil)
        #expect(sut.hasMonthlyBudgetToPresent == false)
        #expect(sut.heroBudgetModel == nil)
        #expect(sut.needsColorForAmountField == false)
        #expect(sut.needsColorForSubtitle == false)
    }

    @Test
    mutating func testOnTrackExpenses() async {
        let mockExpenseRepo: ExpenseRepositoryType = MockExpenseRepository(variation: .onTrackExpenses)
        let mockBudgetMonthRepo: BudgetMonthRepositoryType = MockMonthlyBudgetRepository(variation: .onTrackExpenses)
        sut = HomeViewModel()
        sut.initializeDependencies(.init(expensesRepository: mockExpenseRepo, budgetMonthRepository: mockBudgetMonthRepo))
        await sut.onViewAppear()
        #expect(sut.budgetStatus == .onTrack)
        #expect(sut.budgetStatusCardTitle == "Remaining")
        #expect(sut.hasMonthlyBudgetToPresent == true)
        #expect(sut.cardInfoModels[0].content == "$1,945")
        #expect(sut.cardInfoModels[0].subtitle == "On track")
        #expect(sut.heroBudgetModel?.totalSpent == "$55")
    }

    @Test
    mutating func testNearLimitExpenses() async {
        let mockExpenseRepo: ExpenseRepositoryType = MockExpenseRepository(variation: .nearLimitExpenses)
        let mockBudgetMonthRepo: BudgetMonthRepositoryType = MockMonthlyBudgetRepository(variation: .nearLimitExpenses)
        sut = HomeViewModel()
        sut.initializeDependencies(.init(expensesRepository: mockExpenseRepo, budgetMonthRepository: mockBudgetMonthRepo))
        await sut.onViewAppear()
        #expect(sut.budgetStatus == .nearLimit)
        #expect(sut.budgetStatusCardTitle == "Remaining")
        #expect(sut.hasMonthlyBudgetToPresent == true)
        #expect(sut.cardInfoModels[0].content == "$5")
        #expect(sut.cardInfoModels[0].subtitle == "Near limit")
        #expect(sut.heroBudgetModel?.totalSpent == "$55")
    }

    @Test
    mutating func testOverBudgetExpenses() async {
        let mockExpenseRepo: ExpenseRepositoryType = MockExpenseRepository(variation: .overBudgetExpenses)
        let mockBudgetMonthRepo: BudgetMonthRepositoryType = MockMonthlyBudgetRepository(variation: .overBudgetExpenses)
        sut = HomeViewModel()
        sut.initializeDependencies(.init(expensesRepository: mockExpenseRepo, budgetMonthRepository: mockBudgetMonthRepo))
        await sut.onViewAppear()
        #expect(sut.budgetStatus == .overBudget)
        #expect(sut.budgetStatusCardTitle == "Over by")
        #expect(sut.hasMonthlyBudgetToPresent == true)
        #expect(sut.cardInfoModels[0].content == "$70")
        #expect(sut.cardInfoModels[0].subtitle == "Over budget")
        #expect(sut.heroBudgetModel?.totalSpent == "$110")
    }

    @Test
    mutating func onTapOfsetBudgetButton() async {
        let mockExpenseRepo: ExpenseRepositoryType = MockExpenseRepository(variation: .noExpenses)
        let mockBudgetMonthRepo: BudgetMonthRepositoryType = MockMonthlyBudgetRepository(variation: .noBudgetMonthAvailable)
        sut = HomeViewModel()
        sut.initializeDependencies(.init(expensesRepository: mockExpenseRepo, budgetMonthRepository: mockBudgetMonthRepo))
        await sut.onViewAppear()
        sut.onTapOfSetBudget()
        #expect(sut.bottomViewType == .monthlyBudget)
    }

    @Test
    mutating func onTapOfAddExpenseButton() async {
        let mockExpenseRepo: ExpenseRepositoryType = MockExpenseRepository(variation: .noExpenses)
        let mockBudgetMonthRepo: BudgetMonthRepositoryType = MockMonthlyBudgetRepository(variation: .noBudgetMonthAvailable)
        sut = HomeViewModel()
        sut.initializeDependencies(.init(expensesRepository: mockExpenseRepo, budgetMonthRepository: mockBudgetMonthRepo))
        await sut.onViewAppear()
        sut.onTapOfAddNewExpense()
        #expect(sut.bottomViewType == .addExpense)
    }

    @Test
    mutating func testDismissBottomSheet() async {
        let mockExpenseRepo: ExpenseRepositoryType = MockExpenseRepository(variation: .noExpenses)
        let mockBudgetMonthRepo: BudgetMonthRepositoryType = MockMonthlyBudgetRepository(variation: .noBudgetMonthAvailable)
        sut = HomeViewModel()
        sut.initializeDependencies(.init(expensesRepository: mockExpenseRepo, budgetMonthRepository: mockBudgetMonthRepo))
        await sut.onViewAppear()
        await sut.dismissBottomSheet()
        #expect(sut.bottomViewType == .none)
    }

    @Test
    mutating func updateBudget() async {
        let mockExpenseRepo: ExpenseRepositoryType = MockExpenseRepository(variation: .noExpenses)
        let mockBudgetMonthRepo: BudgetMonthRepositoryType = MockMonthlyBudgetRepository(variation: .noBudgetMonthAvailable)
        sut = HomeViewModel()
        sut.initializeDependencies(.init(expensesRepository: mockExpenseRepo, budgetMonthRepository: mockBudgetMonthRepo))
        await sut.onViewAppear()
        #expect(sut.heroBudgetModel == nil)
        await sut.updateBudgetMonth(with: .createMockBudgetMonth(month: 5, year: 2025, limit: 1000))
        #expect(sut.heroBudgetModel != nil)
        #expect(sut.heroBudgetModel?.usedAmountOutOfAvailable == "$0 of $1,000")
    }
}

import ExpenseTrackerData

final class MockExpenseRepository: ExpenseRepositoryType {

    enum ExpenseRepositoryStubVariation {
        case noExpenses
        case availableExpenses
        case onlyOrphanedExpenses
        case onTrackExpenses
        case nearLimitExpenses
        case overBudgetExpenses

        var fetchExpenses: [ExpenseDomain] {
            switch self {
            case .noExpenses:
                return []
            case .availableExpenses:
                return .expensesMockData
            case .onlyOrphanedExpenses:
                return .orphanedExpensesMockDate
            case .onTrackExpenses:
                return .onTrackExpensesMockData
            case .nearLimitExpenses:
                return .nearLimitExpensesMockData
            case .overBudgetExpenses:
                return .overBudgetExpensesMockData
            }
        }
    }

    private let variation: ExpenseRepositoryStubVariation

    init(variation: ExpenseRepositoryStubVariation) {
        self.variation = variation
    }

    func fetchExpenses(month: Int, year: Int, order: SortOrder) async throws -> [ExpenseDomain] {
        variation.fetchExpenses
    }
    
    func fetchOrphanedExpenses(from date: Date) async throws -> [ExpenseDomain] {
        if variation == .onlyOrphanedExpenses {
            return .orphanedExpensesMockDate
        }
        return []
    }
    
    func addExpense(_ expense: ExpenseTrackerCore.ExpenseDomain, month: Int, year: Int) async throws -> ExpenseDomain {
        variation.fetchExpenses.first ?? .init(amount: 0, category: .other, notes: nil)
    }
    
    func updateExpense(_ expense: ExpenseDomain) async throws {

    }
    
    func deleteExpense(id: UUID) async throws {

    }
    
    func deleteAllOrphanedExpenses(_ expenses: [ExpenseDomain]) async throws {

    }
}

final class MockMonthlyBudgetRepository: BudgetMonthRepositoryType {

    enum BudgetMonthStubVariation {
        case noBudgetMonthAvailable
        case budgetMonthAvailable
        case onTrackExpenses
        case nearLimitExpenses
        case overBudgetExpenses

        var budgetMonth: BudgetMonthDomain? {
            switch self {
            case .noBudgetMonthAvailable:
                return nil
            case .budgetMonthAvailable:
                return .createMockBudgetMonth(month: 5, year: 2026, limit: 2000)
            case .onTrackExpenses:
                return .createMockBudgetMonth(month: 5, year: 2026, limit: 2000, expenses: .onTrackExpensesMockData)
            case .nearLimitExpenses:
                return .createMockBudgetMonth(month: 5, year: 2026, limit: 60, expenses: .nearLimitExpensesMockData)
            case .overBudgetExpenses:
                return .createMockBudgetMonth(month: 5, year: 2026, limit: 40, expenses: .overBudgetExpensesMockData)
            }
        }
    }

    private let variation: BudgetMonthStubVariation

    init (variation: BudgetMonthStubVariation) {
        self.variation = variation
    }

    func addBudgetMonth(_ budgetMonthDomain: ExpenseTrackerCore.BudgetMonthDomain) async throws -> BudgetMonthDomain {
        variation.budgetMonth!
    }

    func fetchBudgetFor(month: Int, year: Int) async throws -> BudgetMonthDomain? {
        variation.budgetMonth
    }

    func fetchAllMonths(sortOrder: SortOrder) async throws -> [BudgetMonthDomain] {
        []
    }

    func rollOver(currentMonth oldMonth: BudgetMonthDomain, to newMonth: Int, and year: Int) async throws -> BudgetMonthDomain {
        .createMockBudgetMonth(month: 5, year: 1, limit: nil)
    }

    func updateLimit(_ limit: Double?, month: Int, year: Int) async throws {

    }

    func updateRollover(_ enabled: Bool, month: Int, year: Int) async throws {

    }
}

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

extension [ExpenseDomain] {
    static var expensesMockData: [ExpenseDomain] {
        var expenses: [ExpenseDomain] = []

        // Addition of 1 to 10
        for amount in 0...10 {
            expenses.append(
                .init(
                    amount: Double(amount),
                    date: Date.mockRandomDate(),
                    category: ExpenseCategory.allCases.randomElement() ?? .other,
                    notes: nil
                )
            )
        }
        return expenses
    }
    static var onTrackExpensesMockData: [ExpenseDomain] {
        expensesMockData
    }
    static var nearLimitExpensesMockData: [ExpenseDomain] {
        expensesMockData
    }
    static var overBudgetExpensesMockData: [ExpenseDomain] {
        expensesMockData + expensesMockData
    }

    static var orphanedExpensesMockDate: [ExpenseDomain] {
        var expenses: [ExpenseDomain] = []

        // Addition of 1 to 5
        for amount in 0...5 {
            expenses.append(
                .init(
                    amount: Double(amount),
                    date: Date.mockRandomDate(),
                    category: ExpenseCategory.allCases.randomElement() ?? .other,
                    notes: nil
                )
            )
        }
        return expenses
    }
}

extension BudgetMonthDomain {
    static func createMockBudgetMonth(
        month: Int,
        year: Int,
        limit: Double?,
        rolloverEnabled: Bool = false,
        rolloverAmount: Double? = nil,
        expenses: [ExpenseDomain] = []
    ) -> BudgetMonthDomain {
        .init(
            month: month,
            year: year,
            limit: limit,
            rolloverEnabled: rolloverEnabled,
            rolloverAmount: rolloverAmount,
            expenses: expenses
        )
    }
}
