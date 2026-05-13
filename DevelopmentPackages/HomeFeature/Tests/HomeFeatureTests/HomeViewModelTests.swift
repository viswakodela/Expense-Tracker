import Testing
import ExpenseTrackerCore
import CoreNavigation
import Foundation
@testable import HomeFeature

@MainActor
struct HomeViewModelTests {
    private var sut: HomeViewModel!
    private var router: MockNavigationRouter!

    @Test
    mutating func testHomeWithNoExpensesAndNoBudgetMonth() async throws {
        let dependencies = AppDependencies(
            expensesRepository: MockExpenseRepository(variation: .noExpenses),
            budgetMonthRepository: MockMonthlyBudgetRepository(variation: .noBudgetMonthAvailable)
        )
        router = MockNavigationRouter()
        sut = HomeViewModel(navigationHandler: router, dependencies: dependencies)
        await sut.onViewAppear()

        #expect(sut.hasMonthlyBudgetToPresent == false)
        #expect(sut.surfaceCardViewModels.count == 2)
        #expect(sut.surfaceCardViewModels[0].title == "Spent so far")
        #expect(sut.surfaceCardViewModels[0].content == "$0")
        #expect(sut.surfaceCardViewModels[0].subtitle == "No limit set")
        #expect(sut.surfaceCardViewModels[1].title == "Avg. per day")
        #expect(sut.surfaceCardViewModels[1].content == "$0")
        let days = Calendar.current.daysRemaining(in: .now)
        #expect(sut.surfaceCardViewModels[1].subtitle == "\(days) days left")
        let heroCardViewModel: HeroCardViewModel = try #require(sut.heroCardViewModel)
        #expect(heroCardViewModel.cardTitle == "Total spent this month")
        #expect(heroCardViewModel.totalSpent == "")
        #expect(heroCardViewModel.overallLimit == "")
        #expect(heroCardViewModel.percentageUsedText == "")
        #expect(heroCardViewModel.progressBarValue == .zero)
    }

    @Test
    mutating func testHomeWithNoExpensesAndHasBudgetMonth() async throws {
        let dependencies = AppDependencies(
            expensesRepository: MockExpenseRepository(variation: .noExpenses),
            budgetMonthRepository: MockMonthlyBudgetRepository(variation: .budgetMonthAvailable)
        )
        router = MockNavigationRouter()
        sut = HomeViewModel(navigationHandler: router, dependencies: dependencies)
        await sut.onViewAppear()

        #expect(sut.hasMonthlyBudgetToPresent == true)
        #expect(sut.surfaceCardViewModels.count == 2)
        let heroCardViewModel = try #require(sut.heroCardViewModel)
        #expect(heroCardViewModel.progressBarValue == .zero)
        #expect(heroCardViewModel.totalSpent == "$0")
        #expect(heroCardViewModel.overallLimit == "$2,000")
        #expect(heroCardViewModel.percentageUsedText == "0 %")
        #expect(heroCardViewModel.cardTitle == "Total spent this month")
    }

    @Test
    mutating func testHomeWithOrphanedExpensesAndNoBudgetMonth() async throws {
        let dependencies = AppDependencies(
            expensesRepository: MockExpenseRepository(variation: .onlyOrphanedExpenses),
            budgetMonthRepository: MockMonthlyBudgetRepository(variation: .noBudgetMonthAvailable)
        )
        router = MockNavigationRouter()
        sut = HomeViewModel(navigationHandler: router, dependencies: dependencies)
        await sut.onViewAppear()

        #expect(sut.hasMonthlyBudgetToPresent == false)
        #expect(sut.surfaceCardViewModels.count == 2)
        #expect(sut.surfaceCardViewModels[0].title == "Spent so far")
        #expect(sut.surfaceCardViewModels[0].content == "$15")
        #expect(sut.surfaceCardViewModels[0].subtitle == "No limit set")
        #expect(sut.surfaceCardViewModels[1].title == "Avg. per day")
        let days = Calendar.current.daysRemaining(in: .now)
        #expect(sut.surfaceCardViewModels[1].subtitle == "\(days) days left")
        let heroCardViewModel: HeroCardViewModel = try #require(sut.heroCardViewModel)
        #expect(heroCardViewModel.cardTitle == "Total spent this month")
        #expect(heroCardViewModel.totalSpent == "")
        #expect(heroCardViewModel.overallLimit == "")
        #expect(heroCardViewModel.percentageUsedText == "")
        #expect(heroCardViewModel.progressBarValue == .zero)
    }

    @Test
    mutating func testOnTrackExpenses() async {
        let dependencies = AppDependencies(
            expensesRepository: MockExpenseRepository(variation: .onTrackExpenses),
            budgetMonthRepository: MockMonthlyBudgetRepository(variation: .onTrackExpenses)
        )
        router = MockNavigationRouter()
        sut = HomeViewModel(navigationHandler: router, dependencies: dependencies)
        await sut.onViewAppear()

        #expect(sut.hasMonthlyBudgetToPresent == true)
        #expect(sut.surfaceCardViewModels[0].title == "Remaining")
        #expect(sut.surfaceCardViewModels[0].content == "$1,945")
        #expect(sut.surfaceCardViewModels[0].subtitle == "On track")
        #expect(sut.heroCardViewModel?.totalSpent == "$55")
    }

    @Test
    mutating func testNearLimitExpenses() async {
        let dependencies = AppDependencies(
            expensesRepository: MockExpenseRepository(variation: .noExpenses),
            budgetMonthRepository: MockMonthlyBudgetRepository(variation: .nearLimitExpenses)
        )
        router = MockNavigationRouter()
        sut = HomeViewModel(navigationHandler: router, dependencies: dependencies)
        await sut.onViewAppear()

        #expect(sut.hasMonthlyBudgetToPresent == true)
        #expect(sut.surfaceCardViewModels[0].title == "Remaining")
        #expect(sut.surfaceCardViewModels[0].content == "$170")
        #expect(sut.surfaceCardViewModels[0].subtitle == "Near limit")
        #expect(sut.heroCardViewModel?.totalSpent == "$1,830")
    }

    @Test
    mutating func testOverBudgetExpenses() async {
        let dependencies = AppDependencies(
            expensesRepository: MockExpenseRepository(variation: .noExpenses),
            budgetMonthRepository: MockMonthlyBudgetRepository(variation: .overBudgetExpenses)
        )
        router = MockNavigationRouter()
        sut = HomeViewModel(navigationHandler: router, dependencies: dependencies)
        await sut.onViewAppear()

        #expect(sut.hasMonthlyBudgetToPresent == true)
        #expect(sut.surfaceCardViewModels[0].title == "Over by")
        #expect(sut.surfaceCardViewModels[0].content == "$485")
        #expect(sut.surfaceCardViewModels[0].subtitle == "Over budget")
        #expect(sut.heroCardViewModel?.totalSpent == "$2,485")
    }

    @Test
    mutating func testOnTapOfSetBudgetFiresSheetAction() async {
        let dependencies = AppDependencies(
            expensesRepository: MockExpenseRepository(variation: .noExpenses),
            budgetMonthRepository: MockMonthlyBudgetRepository(variation: .noBudgetMonthAvailable)
        )
        router = MockNavigationRouter()
        sut = HomeViewModel(navigationHandler: router, dependencies: dependencies)
        await sut.onViewAppear()
        sut.onTapOfSetBudget()

        #expect(router.handledActions.last == .sheet(.monthlyBudget))
    }

    @Test
    mutating func testOnTapOfAddExpenseFiresSheetAction() async {
        let dependencies = AppDependencies(
            expensesRepository: MockExpenseRepository(variation: .noExpenses),
            budgetMonthRepository: MockMonthlyBudgetRepository(variation: .noBudgetMonthAvailable)
        )
        router = MockNavigationRouter()
        sut = HomeViewModel(navigationHandler: router, dependencies: dependencies)
        await sut.onViewAppear()
        sut.onTapOfAddNewExpense()

        #expect(router.handledActions.last == .sheet(.addExpense))
    }

    @Test
    mutating func testDismissBottomSheetFiresDismissAction() async {
        let dependencies = AppDependencies(
            expensesRepository: MockExpenseRepository(variation: .noExpenses),
            budgetMonthRepository: MockMonthlyBudgetRepository(variation: .noBudgetMonthAvailable)
        )
        router = MockNavigationRouter()
        sut = HomeViewModel(navigationHandler: router, dependencies: dependencies)
        await sut.onViewAppear()
        await sut.dismissBottomSheet(withRefresh: false)

        #expect(router.handledActions.contains(.dismiss))
    }
}
