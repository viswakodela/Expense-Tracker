import SwiftUI
import MobileDesignSystem
import CoreNavigation
import ExpenseTrackerCore

public struct SearchView: View {
    @Environment(\.preferredTheme) var theme: Theme
    @State private var viewModel: SearchViewModel

    public init(navigationRouter: any NavigationRouter) {
        _viewModel = State(
            initialValue: SearchViewModel(navigationRouter: navigationRouter)
        )
    }

    var viewModelHandler: () -> SearchViewModel {
        return { self.viewModel }
    }

    public var body: some View {
        ZStack {
            ThemeProvider(theme).colors.backgroundColors.primary.color
                .ignoresSafeArea(.all)
            ScrollView {
                VStack(spacing: 0) {
                    switch viewModel.viewState {
                    case .defaultEmpty:
                        defaultEmptyContent
                    case .defaultWithHistory:
                        defaultWithHistoryContent
                    case .activeFilter, .results:
                        resultsContent
                    case .noResults:
                        noResultsView
                    }
                }
                .padding(.horizontal, 16)
                .animation(.easeInOut(duration: 0.2), value: viewModel.viewState)
            }
        }
        .navigationTitle("Search")
        .searchable(text: $viewModel.searchText, prompt: searchBarPrompt)
        .onChange(of: viewModel.searchText) { viewModel.onSearchTextChanged() }
        .onSubmit(of: .search) { viewModel.onSearchSubmit() }
        .onAppear { viewModel.onViewAppear() }
    }

    private var searchBarPrompt: String {
        if case .category(let cat) = viewModel.activeFilter {
            return "Search in \(cat.rawValue)…"
        }
        return "Search expenses"
    }
}

// MARK: - Formatting & colour helpers

extension SearchView {

    var formattedTotal: String { formattedAmount(viewModel.totalSpend) }

    var sortLabel: String {
        if viewModel.activeFilter == .largestSpend { return "Largest ↓" }
        switch viewModel.sortOrder {
        case .date:     return "Date ↓"
        case .amount:   return "Amount ↓"
        case .category: return "Category"
        }
    }

    func rankLabel(at index: Int) -> String? {
        guard viewModel.activeFilter == .largestSpend else { return nil }
        return "#\(index + 1)"
    }

    func chipLabel(for filter: SearchFilter) -> String {
        switch filter {
        case .thisMonth:
            let formatter = DateFormatter()
            formatter.dateFormat = "MMM yyyy"
            return formatter.string(from: .now)
        case .overAmount(let threshold): return "Over $\(Int(threshold))"
        case .lastDays(let days):        return "Last \(days) days"
        case .largestSpend:              return "Largest spend"
        case .category(let cat):         return cat.rawValue
        }
    }

    func chipColor(for filter: SearchFilter) -> Color {
        switch filter {
        case .thisMonth:    return ThemeProvider(theme).colors.brandColors.primary.color
        case .overAmount:   return ThemeProvider(theme).colors.semanticColors.warning.color
        case .lastDays:     return ThemeProvider(theme).colors.semanticColors.success.color
        case .largestSpend: return ThemeProvider(theme).colors.textColors.primary.color
        case .category:     return ThemeProvider(theme).colors.brandColors.primary.color
        }
    }

    func rowSubtitle(for expense: ExpenseDomain) -> String {
        if case .category = viewModel.activeFilter {
            return relativeDate(for: expense.date)
        }
        return "\(expense.category.rawValue) · \(relativeDate(for: expense.date))"
    }

    func formattedAmount(_ amount: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.maximumFractionDigits = 2
        return formatter.string(from: NSNumber(value: amount)) ?? "$\(amount)"
    }

    func relativeDate(for date: Date) -> String {
        if Calendar.current.isDateInToday(date) { return "Today" }
        if Calendar.current.isDateInYesterday(date) { return "Yesterday" }
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d"
        return formatter.string(from: date)
    }

    func shortDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d"
        return formatter.string(from: date)
    }

    func categoryBackground(_ category: ExpenseCategory) -> Color {
        switch category {
        case .food:          return ThemeProvider(theme).colors.categoryColors.foodBackground.color
        case .transport:     return ThemeProvider(theme).colors.categoryColors.transportBackground.color
        case .health:        return ThemeProvider(theme).colors.categoryColors.healthBackground.color
        case .entertainment: return ThemeProvider(theme).colors.categoryColors.entertainmentBackground.color
        case .housing:       return ThemeProvider(theme).colors.categoryColors.housingBackground.color
        case .other:         return ThemeProvider(theme).colors.categoryColors.otherBackground.color
        }
    }

    func categoryIconColor(_ category: ExpenseCategory) -> Color {
        switch category {
        case .food:          return ThemeProvider(theme).colors.categoryColors.foodIcon.color
        case .transport:     return ThemeProvider(theme).colors.categoryColors.transportIcon.color
        case .health:        return ThemeProvider(theme).colors.categoryColors.healthIcon.color
        case .entertainment: return ThemeProvider(theme).colors.categoryColors.entertainmentIcon.color
        case .housing:       return ThemeProvider(theme).colors.categoryColors.housingIcon.color
        case .other:         return ThemeProvider(theme).colors.categoryColors.otherIcon.color
        }
    }
}

struct FullCategoryTile: View {
    @Environment(\.preferredTheme) private var theme: Theme
    let category: ExpenseCategory
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            CardBase(
                elevation: .low,
                style: .surface,
                padding: EdgeInsets(top: 14, leading: 14, bottom: 14, trailing: 14)
            ) {
                HStack(spacing: 12) {
                    RoundedRectangle(cornerRadius: 9)
                        .fill(background)
                        .frame(width: 40, height: 40)
                        .overlay(
                            Image(systemName: category.systemImageName)
                                .font(.system(size: 18, weight: .medium))
                                .foregroundStyle(iconColor)
                        )
                    Text(category.rawValue)
                        .textStyle(.rowLabel(color: ThemeProvider(theme).colors.textColors.primary.color))
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(ThemeProvider(theme).colors.textColors.tertiary.color)
                }
                .frame(maxWidth: .infinity)
            }
        }
        .buttonStyle(.plain)
    }

    private var background: Color {
        switch category {
        case .food:          return ThemeProvider(theme).colors.categoryColors.foodBackground.color
        case .transport:     return ThemeProvider(theme).colors.categoryColors.transportBackground.color
        case .health:        return ThemeProvider(theme).colors.categoryColors.healthBackground.color
        case .entertainment: return ThemeProvider(theme).colors.categoryColors.entertainmentBackground.color
        case .housing:       return ThemeProvider(theme).colors.categoryColors.housingBackground.color
        case .other:         return ThemeProvider(theme).colors.categoryColors.otherBackground.color
        }
    }

    private var iconColor: Color {
        switch category {
        case .food:          return ThemeProvider(theme).colors.categoryColors.foodIcon.color
        case .transport:     return ThemeProvider(theme).colors.categoryColors.transportIcon.color
        case .health:        return ThemeProvider(theme).colors.categoryColors.healthIcon.color
        case .entertainment: return ThemeProvider(theme).colors.categoryColors.entertainmentIcon.color
        case .housing:       return ThemeProvider(theme).colors.categoryColors.housingIcon.color
        case .other:         return ThemeProvider(theme).colors.categoryColors.otherIcon.color
        }
    }
}

struct CompactCategoryTile: View {
    @Environment(\.preferredTheme) private var theme: Theme
    let category: ExpenseCategory
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 6) {
                RoundedRectangle(cornerRadius: 12)
                    .fill(background)
                    .frame(width: 48, height: 48)
                    .overlay(
                        Image(systemName: category.systemImageName)
                            .font(.system(size: 20, weight: .medium))
                            .foregroundStyle(iconColor)
                    )
                Text(category.rawValue)
                    .textStyle(.caption(color: ThemeProvider(theme).colors.textColors.primary.color))
                    .lineLimit(1)
            }
            .frame(width: 64)
        }
        .buttonStyle(.plain)
    }

    private var background: Color {
        switch category {
        case .food:          return ThemeProvider(theme).colors.categoryColors.foodBackground.color
        case .transport:     return ThemeProvider(theme).colors.categoryColors.transportBackground.color
        case .health:        return ThemeProvider(theme).colors.categoryColors.healthBackground.color
        case .entertainment: return ThemeProvider(theme).colors.categoryColors.entertainmentBackground.color
        case .housing:       return ThemeProvider(theme).colors.categoryColors.housingBackground.color
        case .other:         return ThemeProvider(theme).colors.categoryColors.otherBackground.color
        }
    }

    private var iconColor: Color {
        switch category {
        case .food:          return ThemeProvider(theme).colors.categoryColors.foodIcon.color
        case .transport:     return ThemeProvider(theme).colors.categoryColors.transportIcon.color
        case .health:        return ThemeProvider(theme).colors.categoryColors.healthIcon.color
        case .entertainment: return ThemeProvider(theme).colors.categoryColors.entertainmentIcon.color
        case .housing:       return ThemeProvider(theme).colors.categoryColors.housingIcon.color
        case .other:         return ThemeProvider(theme).colors.categoryColors.otherIcon.color
        }
    }
}

// MARK: - ExpenseCategory SF Symbol mapping

extension ExpenseCategory {
    var systemImageName: String {
        switch self {
        case .food:          return "fork.knife"
        case .transport:     return "car.fill"
        case .health:        return "heart.fill"
        case .entertainment: return "sparkles"
        case .housing:       return "house.fill"
        case .other:         return "square.grid.2x2.fill"
        }
    }
}

// MARK: Localized String
extension SearchView {
    struct LocalizedStrings {
        static let navigationTitle: String = "Search"
        static let emptyContentTitle: String = "Search your expenses"
        static let emptyContentDescription: String = "Find any transaction by merchant, category, or note"
        static let quickFiltersLabel: String = "Quick Filters"
        static let noResultsFoundTitle: String = "No results found"
        static let noResultsFoundDescription: String = "Try a different search term or remove filters"
    }

    struct SFSymbols {
        static let search: String = "magnifyingglass"
    }
}
