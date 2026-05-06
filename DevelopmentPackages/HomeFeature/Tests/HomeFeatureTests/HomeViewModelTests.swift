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
        #expect(sut.heroCardModel == nil)
        #expect(sut.hasMonthlyBudgetToPresent == false)
    }

    @Test
    mutating func testHomeWithNoExpensesAndHasBudgetMonth() async throws {
        let mockExpenseRepo: ExpenseRepositoryType = MockExpenseRepository(variation: .noExpenses)
        let mockBudgetMonthRepo: BudgetMonthRepositoryType = MockMonthlyBudgetRepository(variation: .budgetMonthAvailable)
        sut = HomeViewModel()
        sut.initializeDependencies(.init(expensesRepository: mockExpenseRepo, budgetMonthRepository: mockBudgetMonthRepo))
        await sut.onViewAppear()
        #expect(sut.budgetStatus == .onTrack)
        #expect(sut.budgetStatusCardTitle == "Remaining")
        #expect(sut.hasMonthlyBudgetToPresent == true)
        #expect(sut.cardInfoModels.count == 2)
        let heroCardModel: HeroCardModel = try #require(sut.heroCardModel)
        #expect(heroCardModel.progressBarValue == .zero)
        #expect(heroCardModel.totalSpent == "$0")
        #expect(heroCardModel.overallLimit == "$2,000")
        #expect(heroCardModel.percentageUsedText == "0 %")
        #expect(heroCardModel.cardTitle == "Total spent this month")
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
        #expect(sut.heroCardModel == nil)
        #expect(sut.hasMonthlyBudgetToPresent == false)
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
        #expect(sut.heroCardModel?.totalSpent == "$55")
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
        #expect(sut.heroCardModel?.totalSpent == "$55")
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
        #expect(sut.heroCardModel?.totalSpent == "$110")
    }

    @Test
    mutating func onTapOfsetBudgetButton() async {
        let mockExpenseRepo: ExpenseRepositoryType = MockExpenseRepository(variation: .noExpenses)
        let mockBudgetMonthRepo: BudgetMonthRepositoryType = MockMonthlyBudgetRepository(variation: .noBudgetMonthAvailable)
        sut = HomeViewModel()
        sut.initializeDependencies(.init(expensesRepository: mockExpenseRepo, budgetMonthRepository: mockBudgetMonthRepo))
        await sut.onViewAppear()
        sut.onTapOfSetBudget()

        if case .monthlyBudget(let budget) = sut.bottomViewType {
            #expect(budget?.limit == nil)
        }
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
        #expect(sut.heroCardModel == nil)
        await sut.updateBudgetMonth(with: .createMockBudgetMonth(month: 5, year: 2025, limit: 1000))
        #expect(sut.heroCardModel != nil)
        #expect(sut.heroCardModel?.usedAmountOutOfAvailable == "$0 of $1,000")
    }
}
