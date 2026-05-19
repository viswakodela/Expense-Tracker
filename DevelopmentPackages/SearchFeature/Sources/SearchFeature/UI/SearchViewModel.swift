//
//  SearchViewModel.swift
//  SearchFeature
//

import SwiftUI
import ExpenseTrackerCore
import CoreNavigation
import Utilities

// MARK: - View State

enum SearchViewState: Equatable {
    /// No query, no filter — first launch, no saved searches.
    case defaultEmpty
    /// No query, no filter — returning user with saved recent searches.
    case defaultWithHistory
    /// A filter chip or category is active, no text typed yet.
    case activeFilter(SearchFilter)
    /// Query or filter produced at least one result.
    case results
    /// Query or filter produced zero results.
    case noResults
}

// MARK: - ViewModel

@MainActor
@Observable
final class SearchViewModel {

    // MARK: - Observable state
    var searchText: String = ""
    private(set) var activeFilter: SearchFilter? = nil
    private(set) var sortOrder: SearchSortOrder = .date
    private(set) var viewState: SearchViewState = .defaultEmpty
    private var isViewAppeared = false

    // Quick Filters
    private(set) var quickFilters: [SearchFilter] = .quickFilter

    // Pagination
    private(set) var loadedExpenses: [ExpenseDomain] = []
    private(set) var hasMore: Bool = false
    private(set) var isFetching: Bool = false

    // Recent searches (up to 5, persisted in UserDefaults)
    private(set) var recentSearches: [String] = []

    // MARK: - Private pagination state
    private var currentOffset: Int = 0

    /// Used for filter-only mode: true DB offset pagination.
    private let filterPageSize = 20

    /// Used for text-search mode: fetch a large window from DB, text-filter in Swift.
    /// Offset is meaningless when text must be applied post-fetch, so we grab all
    /// filter-matching records up to this cap and text-filter them in memory.
    private let textSearchFetchLimit = 500

    // MARK: - Task cancellation
    private var fetchTask: Task<Void, Never>?

    // MARK: - Injected
    private let router: any NavigationRouter
    private let expensesRepository: any ExpenseRepositoryType

    // MARK: - Init

    init(
        navigationRouter: any NavigationRouter,
        dependencies: AppDependencies = .shared
    ) {
        self.router = navigationRouter
        self.expensesRepository = dependencies.expensesRepository
        self.recentSearches = Self.loadRecentSearches()
    }

    // MARK: - Lifecycle

    func onViewAppear() {
        guard !isViewAppeared else { return }
        isViewAppeared = true
        refreshViewState()
    }

    // MARK: - Search text

    /// Call this from the View via `.onChange(of: viewModel.searchText)`.
    func onSearchTextChanged() {
        if searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && activeFilter == nil {
            // Back to default — no fetch needed
            cancelAndReset()
            refreshViewState()
        } else {
            resetAndFetch()
        }
    }

    /// Call when the user submits the search bar (keyboard return / search button).
    func onSearchSubmit() {
        let trimmed = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        saveRecentSearch(trimmed)
    }

    /// Pre-fills the search bar with a saved recent query and fires a fetch.
    func applyRecentSearch(_ query: String) {
        searchText = query
        resetAndFetch()
    }

    func clearRecentSearches() {
        recentSearches = []
        UserDefaults.standard.removeObject(forKey: Self.recentSearchesKey)
        refreshViewState()
    }

    // MARK: - Filters

    func onQuickFilter(_ filter: SearchFilter) {
        activeFilter = filter
        sortOrder = defaultSortOrder(for: filter)
        resetAndFetch()
    }

    func clearFilter() {
        activeFilter = nil
        sortOrder = .date
        resetAndFetch()
    }

    func applySortOrder(_ order: SearchSortOrder) {
        sortOrder = order
        resetAndFetch()
    }

    // MARK: - Pagination trigger

    /// Call from the last visible row's `.onAppear` to load the next page.
    /// Only meaningful in filter-only mode — text-search mode fetches everything upfront.
    func loadNextPageIfNeeded(for expense: ExpenseDomain) {
        guard expense.id == loadedExpenses.last?.id,
              hasMore,
              !isFetching else {
            return
        }
        fetchTask = Task { await fetchNextPage() }
    }

    // MARK: - Computed helpers

    /// The list the UI actually renders, with text filtering applied when relevant.
    var visibleExpenses: [ExpenseDomain] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else { return loadedExpenses }
        return loadedExpenses.filter { matches($0, query: query) }
    }

    var resultCount: Int { visibleExpenses.count }
    var totalSpend: Double { visibleExpenses.reduce(0) { $0 + $1.amount } }
}

// MARK: - Private fetch logic

private extension SearchViewModel {

    var isTextSearchActive: Bool {
        !searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    func resetAndFetch() {
        fetchTask?.cancel()
        loadedExpenses = []
        currentOffset = 0
        hasMore = false
        fetchTask = Task { await fetchNextPage() }
    }

    func cancelAndReset() {
        fetchTask?.cancel()
        loadedExpenses = []
        currentOffset = 0
        hasMore = false
        isFetching = false
    }

    func fetchNextPage() async {
        guard !Task.isCancelled else { return }
        isFetching = true
        defer {
            isFetching = false
            refreshViewState()
        }

        do {
            let page: [ExpenseDomain]

            if isTextSearchActive {
                // Text-search mode: pull a large window from DB (filter predicate only),
                // then text-filter in Swift inside visibleExpenses.
                // We do a single fetch with no offset — pagination is render-level.
                page = try await expensesRepository.searchExpenses(
                    filter: activeFilter,
                    sortOrder: sortOrder,
                    fetchLimit: textSearchFetchLimit,
                    fetchOffset: 0
                )
                loadedExpenses = page
                hasMore = false
            } else {
                // Filter-only mode: true DB offset pagination.
                page = try await expensesRepository.searchExpenses(
                    filter: activeFilter,
                    sortOrder: sortOrder,
                    fetchLimit: filterPageSize,
                    fetchOffset: currentOffset
                )
                loadedExpenses.append(contentsOf: page)
                currentOffset += page.count
                // If a full page came back there may be more records.
                hasMore = page.count == filterPageSize
            }
        } catch {
            // Keep whatever was already loaded; the user can retry by scrolling or re-typing.
            print("SearchViewModel fetch error: \(error)")
        }
    }

    // MARK: - View state

    func refreshViewState() {
        let isActive = isTextSearchActive || activeFilter != nil

        if !isActive {
            viewState = recentSearches.isEmpty ? .defaultEmpty : .defaultWithHistory
            return
        }

        if let filter = activeFilter, searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            // A chip is active but no text — keep filter state until results arrive
            if !isFetching {
                viewState = visibleExpenses.isEmpty ? .noResults : .activeFilter(filter)
            }
            return
        }

        if !isFetching {
            viewState = visibleExpenses.isEmpty ? .noResults : .results
        }
    }

    // MARK: - Text matching

    func matches(_ expense: ExpenseDomain, query: String) -> Bool {
        expense.merchantName.localizedCaseInsensitiveContains(query)
        || expense.category.rawValue.localizedCaseInsensitiveContains(query)
        || (expense.notes?.localizedCaseInsensitiveContains(query) ?? false)
    }

    // MARK: - Sort defaults

    func defaultSortOrder(for filter: SearchFilter) -> SearchSortOrder {
        switch filter {
        case .overAmount, .largestSpend:
            return .amount
        default:
            return .date
        }
    }
}

// MARK: - Recent searches persistence

private extension SearchViewModel {

    static let recentSearchesKey = "search_recent_queries"
    static let maxRecentSearches = 5

    static func loadRecentSearches() -> [String] {
        guard
            let data = UserDefaults.standard.data(forKey: recentSearchesKey),
            let decoded = try? JSONDecoder().decode([String].self, from: data)
        else { return [] }
        return decoded
    }

    func saveRecentSearch(_ query: String) {
        var updated = recentSearches.filter { $0 != query } // deduplicate
        updated.insert(query, at: 0)
        recentSearches = Array(updated.prefix(Self.maxRecentSearches))
        if let encoded = try? JSONEncoder().encode(recentSearches) {
            UserDefaults.standard.set(encoded, forKey: Self.recentSearchesKey)
        }
    }
}
