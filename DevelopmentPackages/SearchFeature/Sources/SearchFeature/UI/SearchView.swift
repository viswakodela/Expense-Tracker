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
        ContentUnavailableView(
            LocalizedStrings.emptySearchTitle,
            systemImage: SFSymbols.search,
            description: Text(LocalizedStrings.emptySearchDescription)
        )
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
