import SwiftUI
import MobileDesignSystem
import CoreNavigation

public struct SearchView: View {
    @Environment(\.preferredTheme) private var theme: Theme
    @State private var viewModel: SearchViewModel

    public init(navigationRouter: NavigationRouter) {
        _viewModel = State(
            initialValue: SearchViewModel(router: navigationRouter)
        )
    }

    public var body: some View {
        ZStack {
            backgroundColor
            mainContent
        }
        .navigationTitle("Search")
        .searchable(text: $viewModel.searchText)
    }

    private var backgroundColor: some View {
        ThemeProvider(theme).colors.backgroundColors.primary.color
            .ignoresSafeArea(.all)
    }

    @ViewBuilder
    private var mainContent: some View {
        ScrollView {
            if viewModel.searchText.isEmpty {
                contentUnavailableView
            } else {
                // TODO: Implement Searched view
                EmptyView()
            }
        }
    }

    @ViewBuilder
    private var contentUnavailableView: some View {
        ContentUnavailableView {
            Image(systemName: SFSymbols.search)
                .resizable()
                .frame(width: 32, height: 32)
                .padding(20)
                .background {
                    ThemeProvider(theme).colors.categoryColors.entertainmentBackground.color
                }
                .foregroundStyle(ThemeProvider(theme).colors.categoryColors.entertainmentIcon.color)
                .clipShape(RoundedRectangle(cornerRadius: 20))
                .padding(.bottom, 16)
            Text(LocalizedStrings.emptySearchTitle)
                .textStyle(.sectionTitle(color: ThemeProvider(theme).colors.textColors.primary.color))
            Text(LocalizedStrings.emptySearchDescription)
                .textStyle(.caption(color: ThemeProvider(theme).colors.textColors.secondary.color))
        }
        .padding(.top, 32)
    }
}

private extension SearchView {
    struct LocalizedStrings {
        static let emptySearchTitle: String = "Search your expenses"
        static let emptySearchDescription: String = "Find any transaction by merchant or category"
    }

    struct SFSymbols {
        static let search: String = "magnifyingglass"
    }
}
