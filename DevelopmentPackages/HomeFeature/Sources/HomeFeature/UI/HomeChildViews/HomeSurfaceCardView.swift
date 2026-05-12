//
//  HomeSurfaceCardView.swift
//  HomeFeature
//
//  Created by Viswa Kodela on 2026-05-02.
//

import SwiftUI
import MobileDesignSystem
import ExpenseTrackerCore

struct HomeSurfaceCardView: View {

    @Environment(\.preferredTheme) private var theme: Theme
    @Bindable var viewModel: SurfaceCardViewModel
    @State private var contentText: String

    init(viewModel: SurfaceCardViewModel) {
        self.viewModel = viewModel
        self._contentText = State(initialValue: viewModel.content)
    }

    var body: some View {
        CardBase.surface {
            VStack(alignment: .leading, spacing: 4) {
                Text(viewModel.title)
                    .textStyle(.caption(color: ThemeProvider(theme).colors.textColors.secondary.color))
                Text(contentText)
                    .textStyle(.sheetTitle(color: amountFieldColor))
                    .contentTransition(.numericText())
                Text(viewModel.subtitle)
                    .textStyle(.caption(color: subtitleColor, bold: viewModel.needsColorForSubtitleField))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .onChange(of: viewModel.content) { _, newValue in
            withAnimation(.easeInOut) { contentText = newValue }
        }
    }

    private var amountFieldColor: Color {
        guard viewModel.needsColorForAmountField, let budgetStatus = viewModel.budgetStatus else {
            return ThemeProvider(theme).colors.textColors.primary.color
        }
        switch budgetStatus {
        case .onTrack: return ThemeProvider(theme).colors.textColors.primary.color
        case .nearLimit: return ThemeProvider(theme).colors.semanticColors.warning.color
        case .overBudget: return ThemeProvider(theme).colors.semanticColors.danger.color
        }
    }

    private var subtitleColor: Color {
        guard viewModel.needsColorForSubtitleField, let budgetStatus = viewModel.budgetStatus else {
            return ThemeProvider(theme).colors.textColors.secondary.color
        }
        if !viewModel.hasExpenses {
            return ThemeProvider(theme).colors.textColors.link.color
        }
        switch budgetStatus {
        case .onTrack: return ThemeProvider(theme).colors.semanticColors.success.color
        case .nearLimit: return ThemeProvider(theme).colors.semanticColors.warning.color
        case .overBudget: return ThemeProvider(theme).colors.semanticColors.danger.color
        }
    }
}
