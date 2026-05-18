//
//  SearchView+SectionBuilders.swift
//  SearchFeature
//
//  Created by Viswa Kodela on 2026-05-18.
//

import SwiftUI
import MobileDesignSystem
import ExpenseTrackerCore

// MARK: - State sections
extension SearchView {

    var defaultEmptyContent: some View {
        VStack(spacing: 28) {
            heroPrompt
            quickFiltersGrid
            categoryBrowseSection(compact: false)
        }
        .padding(.top, 24)
        .padding(.bottom, 32)
    }

    var defaultWithHistoryContent: some View {
        VStack(spacing: 28) {
            recentSearchesSection
            quickFiltersGrid
            categoryBrowseSection(compact: true)
        }
        .padding(.top, 16)
        .padding(.bottom, 32)
    }

    var resultsContent: some View {
        VStack(spacing: 0) {
            if viewModelHandler().activeFilter != nil {
                filterChipRow
                    .padding(.top, 12)
                    .padding(.bottom, 8)
            }

            contextBanners

            resultsMetaBar

            if viewModelHandler().visibleExpenses.isEmpty && viewModelHandler().isFetching {
                ProgressView().padding(.top, 40)
            } else {
                expenseList
            }

            Spacer(minLength: 32)
        }
        .padding(.top, 8)
    }

    var noResultsView: some View {
        VStack(spacing: 12) {
            RoundedRectangle(cornerRadius: 16)
                .fill(ThemeProvider(theme).colors.backgroundColors.secondary.color)
                .frame(width: 56, height: 56)
                .overlay(
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 22, weight: .medium))
                        .foregroundStyle(ThemeProvider(theme).colors.textColors.secondary.color)
                )
            Text("No results found")
                .textStyle(.sectionTitle(color: ThemeProvider(theme).colors.textColors.primary.color))
            Text("Try a different search term or remove filters")
                .textStyle(.caption(color: ThemeProvider(theme).colors.textColors.secondary.color))
                .multilineTextAlignment(.center)
        }
        .padding(.horizontal, 32)
        .padding(.top, 80)
    }
}

// MARK: - Section builders
extension SearchView {
    var heroPrompt: some View {
        ContentUnavailableView {
            Image(systemName: SFSymbols.search)
                .resizable()
                .frame(width: 32, height: 32)
                .padding(20)
                .background {
                    ThemeProvider(theme).colors.categoryColors.entertainmentBackground.color
                }
                .clipShape(RoundedRectangle(cornerRadius: 20))
                .padding(10)
            Text(LocalizedStrings.emptyContentTitle)
                .textStyle(.sectionTitle(color: ThemeProvider(theme).colors.textColors.primary.color))
            Text(LocalizedStrings.emptyContentDescription)
                .textStyle(.caption(color: ThemeProvider(theme).colors.textColors.secondary.color))
        }
    }

    var quickFiltersGrid: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Quick Filters")
                .textStyle(.overline(color: ThemeProvider(theme).colors.textColors.secondary.color))
                .padding(.horizontal, 16)

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                QuickFilterCard(
                    icon: "calendar",
                    title: "This month",
                    color: ThemeProvider(theme).colors.brandColors.primary.color,
                    action: { viewModelHandler().applyFilter(.thisMonth) }
                )
                QuickFilterCard(
                    icon: "dollarsign.circle",
                    title: "Over $100",
                    color: ThemeProvider(theme).colors.semanticColors.warning.color,
                    action: { viewModelHandler().applyFilter(.overAmount(100)) }
                )
                QuickFilterCard(
                    icon: "clock.arrow.circlepath",
                    title: "Last 7 days",
                    color: ThemeProvider(theme).colors.semanticColors.success.color,
                    action: { viewModelHandler().applyFilter(.lastDays(7)) }
                )
                QuickFilterCard(
                    icon: "chart.bar.fill",
                    title: "Largest spend",
                    color: ThemeProvider(theme).colors.textColors.primary.color,
                    action: { viewModelHandler().applyFilter(.largestSpend) }
                )
            }
            .padding(.horizontal, 16)
        }
    }

    @ViewBuilder
    func categoryBrowseSection(compact: Bool) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Browse by Category")
                .textStyle(.overline(color: ThemeProvider(theme).colors.textColors.secondary.color))
                .padding(.horizontal, 16)

            if compact {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 16) {
                        ForEach(ExpenseCategory.allCases) { category in
                            CompactCategoryTile(category: category) {
                                viewModelHandler().applyFilter(.category(category))
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                }
            } else {
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                    ForEach(ExpenseCategory.allCases) { category in
                        FullCategoryTile(category: category) {
                            viewModelHandler().applyFilter(.category(category))
                        }
                    }
                }
                .padding(.horizontal, 16)
            }
        }
    }

    var recentSearchesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Recent Searches")
                    .textStyle(.overline(color: ThemeProvider(theme).colors.textColors.secondary.color))
                Spacer()
                Button("Clear") { viewModelHandler().clearRecentSearches() }
                    .textStyle(.caption(color: ThemeProvider(theme).colors.textColors.link.color, bold: true))
            }
            .padding(.horizontal, 16)

            CardBase(elevation: .low, style: .surface, padding: .zero) {
                VStack(spacing: 0) {
                    ForEach(Array(viewModelHandler().recentSearches.enumerated()), id: \.offset) { index, query in
                        Button { viewModelHandler().applyRecentSearch(query) } label: {
                            HStack(spacing: 12) {
                                Image(systemName: "clock")
                                    .font(.system(size: 14, weight: .medium))
                                    .foregroundStyle(ThemeProvider(theme).colors.textColors.secondary.color)
                                    .frame(width: 20)
                                Text(query)
                                    .textStyle(.rowBody(color: ThemeProvider(theme).colors.textColors.primary.color))
                                Spacer()
                                Image(systemName: "arrow.up.left")
                                    .font(.system(size: 12, weight: .medium))
                                    .foregroundStyle(ThemeProvider(theme).colors.textColors.secondary.color)
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 13)
                        }
                        .buttonStyle(.plain)
                        if index < viewModelHandler().recentSearches.count - 1 {
                            Divider().padding(.leading, 48)
                        }
                    }
                }
            }
            .padding(.horizontal, 16)
        }
    }

    // MARK: Filter chips

    var filterChipRow: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                if let filter = viewModelHandler().activeFilter {
                    activeChip(for: filter)
                        .transition(
                            .asymmetric(
                                insertion: .scale(scale: 0.9).combined(with: .opacity),
                                removal:   .scale(scale: 0.9).combined(with: .opacity)
                            )
                        )
                }
            }
            .padding(.horizontal, 16)
        }
        .animation(.spring(response: 0.3, dampingFraction: 0.8), value: viewModelHandler().activeFilter)
    }

    func activeChip(for filter: SearchFilter) -> some View {
        let color = chipColor(for: filter)
        return HStack(spacing: 6) {
            Text(chipLabel(for: filter))
                .textStyle(.caption(color: color, bold: true))
            Button {
                withAnimation(.easeIn(duration: 0.15)) { viewModelHandler().clearFilter() }
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 9, weight: .bold))
                    .foregroundStyle(color)
                    .padding(4)
                    .background(color.opacity(0.15))
                    .clipShape(Circle())
            }
        }
        .padding(.leading, 12)
        .padding(.trailing, 8)
        .padding(.vertical, 6)
        .background(color.opacity(0.12))
        .overlay(Capsule().strokeBorder(color, lineWidth: 1))
        .clipShape(Capsule())
    }

    // MARK: Context banners

    @ViewBuilder
    var contextBanners: some View {
        if case .lastDays(let days) = viewModelHandler().activeFilter {
            let start = Calendar.current.date(byAdding: .day, value: -days, to: .now)!
            HStack(spacing: 6) {
                Image(systemName: "calendar")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(ThemeProvider(theme).colors.semanticColors.success.color)
                Text("\(shortDate(start)) — \(shortDate(.now))")
                    .textStyle(.caption(color: ThemeProvider(theme).colors.semanticColors.success.color, bold: true))
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(ThemeProvider(theme).colors.semanticColors.success.color.opacity(0.10))
            .clipShape(RoundedRectangle(cornerRadius: 10))
            .padding(.horizontal, 16)
            .padding(.bottom, 8)
        }

        if case .overAmount = viewModelHandler().activeFilter {
            HStack(spacing: 6) {
                Image(systemName: "info.circle")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(ThemeProvider(theme).colors.semanticColors.warning.color)
                Text("Showing transactions ≥ $100 across all time")
                    .textStyle(.caption(color: ThemeProvider(theme).colors.textColors.secondary.color))
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(ThemeProvider(theme).colors.semanticColors.warning.color.opacity(0.08))
            .clipShape(RoundedRectangle(cornerRadius: 10))
            .padding(.horizontal, 16)
            .padding(.bottom, 8)
        }
    }

    // MARK: Results meta bar

    var resultsMetaBar: some View {
        HStack(spacing: 0) {
            HStack(spacing: 0) {
                Text("\(viewModelHandler().resultCount)")
                    .textStyle(.caption(color: ThemeProvider(theme).colors.textColors.primary.color, bold: true))
                Text(" transactions · \(formattedTotal)")
                    .textStyle(.caption(color: ThemeProvider(theme).colors.textColors.secondary.color))
            }
            Spacer()
            sortSelectorButton
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 10)
    }

    var sortSelectorButton: some View {
        let isLargest = viewModelHandler().activeFilter == .largestSpend
        let labelColor: Color = isLargest ? .white : ThemeProvider(theme).colors.textColors.primary.color
        let bgColor: Color = isLargest
        ? ThemeProvider(theme).colors.backgroundColors.hero.color
        : ThemeProvider(theme).colors.backgroundColors.secondary.color
        return Menu {
            Button("Date") {
                viewModelHandler().applySortOrder(.date)
            }
            Button("Amount") {
                viewModelHandler().applySortOrder(.amount)
            }
            Button("Category") {
                viewModelHandler().applySortOrder(.category)
            }
        } label: {
            HStack(spacing: 4) {
                Text(sortLabel)
                    .textStyle(.caption(color: labelColor, bold: true))
                Image(systemName: "chevron.down")
                    .font(.system(size: 9, weight: .semibold))
                    .foregroundStyle(labelColor)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(bgColor)
            .clipShape(Capsule())
        }
    }

    // MARK: Expense list

    var expenseList: some View {
        VStack(spacing: 0) {
            CardBase(elevation: .low, style: .surface, padding: .zero) {
                LazyVStack(spacing: 0) {
                    ForEach(Array(viewModelHandler().visibleExpenses.enumerated()), id: \.element.id) { index, expense in
                        expenseRow(expense, rank: rankLabel(at: index))
                            .onAppear { viewModelHandler().loadNextPageIfNeeded(for: expense) }
                        if index < viewModelHandler().visibleExpenses.count - 1 {
                            Divider().padding(.leading, 68)
                        }
                    }
                }
            }
            .padding(.horizontal, 16)

            if viewModelHandler().isFetching {
                ProgressView().padding(.vertical, 16)
            }
        }
    }

    func expenseRow(_ expense: ExpenseDomain, rank: String? = nil) -> some View {
        HStack(spacing: 12) {
            // Category icon tile
            RoundedRectangle(cornerRadius: 9)
                .fill(categoryBackground(expense.category))
                .frame(width: 40, height: 40)
                .overlay(
                    Image(systemName: expense.category.systemImageName)
                        .font(.system(size: 18, weight: .medium))
                        .foregroundStyle(categoryIconColor(expense.category))
                )

            VStack(alignment: .leading, spacing: 2) {
                Text(expense.merchantName)
                    .textStyle(.rowLabel(color: ThemeProvider(theme).colors.textColors.primary.color, lineLimit: 1))
                HStack(spacing: 4) {
                    if let rank {
                        Text(rank)
                            .textStyle(.caption(color: ThemeProvider(theme).colors.textColors.secondary.color, bold: true))
                    }
                    Text(rowSubtitle(for: expense))
                        .textStyle(.caption(color: ThemeProvider(theme).colors.textColors.secondary.color))
                }
            }

            Spacer()

            Text(formattedAmount(expense.amount))
                .textStyle(.rowLabel(color: ThemeProvider(theme).colors.textColors.primary.color))
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 13)
        .frame(minHeight: 44)
        .contentShape(Rectangle())
        //        .onTapGesture { viewModel.onTapExpense(expense) }
    }
}

// MARK: - Sub-view structs

struct QuickFilterCard: View {
    @Environment(\.preferredTheme) private var theme: Theme
    let icon: String
    let title: String
    let color: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            CardBase(
                elevation: .low,
                style: .surface,
                padding: EdgeInsets(top: 16, leading: 16, bottom: 16, trailing: 16)
            ) {
                HStack(spacing: 12) {
                    Image(systemName: icon)
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundStyle(color)
                        .frame(width: 24)
                    Text(title)
                        .textStyle(.rowLabel(color: ThemeProvider(theme).colors.textColors.primary.color))
                    Spacer()
                }
                .frame(maxWidth: .infinity)
            }
        }
        .buttonStyle(.plain)
    }
}
