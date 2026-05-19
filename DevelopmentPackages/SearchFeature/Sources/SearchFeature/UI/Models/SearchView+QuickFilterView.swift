//
//  File.swift
//  SearchFeature
//
//  Created by Viswa Kodela on 2026-05-18.
//

import MobileDesignSystem
import SwiftUI
import ExpenseTrackerCore

extension SearchFilter: Identifiable {
    public var id: String {
        title
    }

    var title: String {
        switch self {
        case .thisMonth: return "This Month"
        case .overAmount: return "Over $100"
        case .lastDays(let numberOfDays): return "Last \(numberOfDays) Days"
        case .largestSpend: return "Largest Spend"
        case .category: return ""
        }
    }

    var systemImage: String {
        switch self {
        case .thisMonth: return "calendar"
        case .overAmount: return "dollarsign"
        case .lastDays: return "clock"
        case .largestSpend: return "arrow.up.right"
        case .category: return ""
        }
    }
}

extension Array where Element == SearchFilter {
    static var quickFilter: [SearchFilter] {
        return [.thisMonth, .overAmount(100), .lastDays(7), .largestSpend]
    }
}

extension SearchView {

    func filterImageBGColor(for filter: SearchFilter) -> Color {
        switch filter {
        case .thisMonth: ThemeProvider(theme).colors.categoryColors.entertainmentBackground.color
        case .overAmount: ThemeProvider(theme).colors.categoryColors.foodBackground.color
        case .lastDays: ThemeProvider(theme).colors.categoryColors.housingBackground.color
        case .largestSpend: ThemeProvider(theme).colors.categoryColors.healthBackground.color
        default: Color.clear
        }
    }

    func filterImageForegroundColor(for filter: SearchFilter) -> Color {
        switch filter {
        case .thisMonth: ThemeProvider(theme).colors.categoryColors.entertainmentIcon.color
        case .overAmount: ThemeProvider(theme).colors.categoryColors.foodIcon.color
        case .lastDays: ThemeProvider(theme).colors.categoryColors.housingIcon.color
        case .largestSpend: ThemeProvider(theme).colors.categoryColors.healthIcon.color
        default: .clear
        }
    }

    var quickFiltersGrid: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Quick Filters")
                .textStyle(.overline(color: ThemeProvider(theme).colors.textColors.secondary.color))
            TwoColumnGrid {
                ForEach(viewModelHandler().quickFilters) { filter in
                    Button {
                        viewModelHandler().onQuickFilter(filter)
                    } label: {
                        CardBase(
                            elevation: .low,
                            style: .surface,
                            padding: EdgeInsets(top: 16, leading: 16, bottom: 16, trailing: 16)
                        ) {
                            HStack(spacing: 12) {
                                Image(systemName: filter.systemImage)
                                    .textStyle(.caption(color: filterImageForegroundColor(for: filter)))
                                    .padding(8)
                                    .background {
                                        filterImageBGColor(for: filter)
                                    }
                                    .clipShape(RoundedRectangle(cornerRadius: 10))
                                Text(filter.title)
                                    .textStyle(.rowLabel(color: ThemeProvider(theme).colors.textColors.primary.color))
                                Spacer()
                            }
                            .multilineTextAlignment(.leading)
                            .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }
}
