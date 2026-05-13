//
//  MonthlyBudgetView.swift
//  HomeFeature
//
//  Created by Viswa Kodela on 2026-04-27.
//

import SwiftUI
import MobileDesignSystem

struct MonthlyBudgetView: View {

    @Environment(\.preferredTheme) var theme: Theme
    @Environment(HomeViewModel.self) var parentViewModel: HomeViewModel

    @State private var viewModel: MonthlyBudgetViewModel
    @FocusState private var isTexFieldFocused: Bool
    private typealias LocalizedStrings = MonthlyBudgetViewModel.LocalizedStrings
    
    init(mode: MonthlyBudgetViewModel.Mode) {
        self._viewModel = State(initialValue: MonthlyBudgetViewModel(mode: mode))
    }
    
    var body: some View {
        ZStack {
            ThemeProvider(theme).colors.backgroundColors.secondary.color
                .ignoresSafeArea()
            ScrollView {
                VStack(spacing: 8) {
                    if viewModel.showUnsavedWarning {
                        unsavedChangesWarning
                            .transition(.move(edge: .top).combined(with: .opacity))
                    }
                    screenTitle
                    screenSubtitle
                    currencyInputField
                        .padding(.bottom, 16)
                    budgetPresetOptionsView
                        .padding(.bottom, 16)
                    rollOverToggleView
                        .padding(.bottom, 16)
                }
                .padding(.vertical, 16)
                .padding(.horizontal, 20)
            }
            .padding(.top, 30)
            .onAppear {
                viewModel.onViewAppear()
            }
            .onChange(of: viewModel.amount) { _, amount in
                viewModel.invalidatePresetSelectionIfNeeded(amount: amount ?? .zero)
            }
            .onTapGesture {
                isTexFieldFocused = false
            }
            .gesture(
                DragGesture().onChanged { _ in
                    isTexFieldFocused = false
                }
            )
        }
        .safeAreaInset(edge: .bottom, content: {
            VStack(spacing: 16) {
                saveBudgetButton
                    .padding(.all, 16)
                deleteBudgetButton
            }
        })
        .interactiveDismissDisabled(viewModel.hasUnsavedChanges)
        .background(
            SheetDismissAttemptDetector {
                viewModel.handleDismissAttempt()
            }
        )
    }

    private var unsavedChangesWarning: some View {
        UnsavedChangesWarningView(
            pills: viewModel.unsavedPills,
            onKeepEditing: {
                withAnimation(.easeInOut(duration: 0.18)) {
                    viewModel.showUnsavedWarning = false
                }
            },
            onDiscard: {
                viewModel.showUnsavedWarning = false
                Task {
                    await parentViewModel.dismissBottomSheet(withRefresh: false)
                }
            }
        )
    }

    private var screenTitle: some View {
        HStack(alignment: .center) {
            Text(LocalizedStrings.screenTitle)
                .textStyle(.pageTitle(color: ThemeProvider(theme).colors.textColors.primary.color))
            Spacer()
            Button {
                if viewModel.handleDismissAttempt() {
                    Task {
                        await parentViewModel.dismissBottomSheet(withRefresh: false)
                    }
                }
            } label: {
                Image(systemName: "xmark")
                    .padding(4)
                    .frame(width: 36, height: 36)
                    .background(ThemeProvider(theme).colors.backgroundColors.tertiary.color)
                    .foregroundStyle(.gray)
                    .clipShape(.circle)
                    .contentShape(Rectangle())
            }
        }
    }
    
    private var screenSubtitle: some View {
        Text(LocalizedStrings.screenSubtitle)
            .textStyle(.fieldLabel(color: ThemeProvider(theme).colors.textColors.secondary.color))
    }
    
    private var currencyInputField: some View {
        CurrencyInputField(
            infoTitle: LocalizedStrings.infoText,
            value: $viewModel.amount,
            isTextFieldFocused: $isTexFieldFocused,
            validators: [CurrencyInputFieldValidator()],
            placeholderString: LocalizedStrings.textFieldPlaceholder,
            helperText: LocalizedStrings.helperText,
            keyboardType: .decimalPad
        )
    }
    
    private var budgetPresetOptionsView: some View {
        VStack(alignment: .leading) {
            createSectionTitle(with: LocalizedStrings.quickPresetsText)
            PillButtonSelectorView(
                options: viewModel.presetBudgetAmounts,
                selected: $viewModel.selectedPresetBudgetAmount
            ) { selectedAmount in
                viewModel.onTapOfPreset(amount: selectedAmount)
            }
        }
    }
    
    private var rollOverToggleView: some View {
        VStack(alignment: .leading) {
            createSectionTitle(with: LocalizedStrings.optionsText)
            CardBase(
                elevation: .none,
                style: .custom(ThemeProvider(theme).colors.backgroundColors.primary.color),
                padding: .init(top: 16, leading: 16, bottom: 16, trailing: 16)
            ) {
                HStack {
                    Image(systemName: "repeat")
                        .padding(6)
                        .background {
                            ThemeProvider(theme).colors.backgroundColors.secondary.color
                        }
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                    VStack(alignment: .leading, spacing: 4) {
                        Text(LocalizedStrings.unusedBudgetTitle)
                            .textStyle(.rowBody(color: ThemeProvider(theme).colors.textColors.primary.color, bold: true))
                        Text(LocalizedStrings.unusedBudgetHelperText)
                            .textStyle(.fieldLabel(color: ThemeProvider(theme).colors.textColors.secondary.color))
                    }
                    Spacer()
                    Toggle("", isOn: $viewModel.isRollOverToggleOn)
                        .labelsHidden()
                }
            }
        }
    }

    private var saveBudgetButton: some View {
        Button {
            Task {
                if await viewModel.onTapOfSaveBudgetLimit() {
                    await parentViewModel.dismissBottomSheet()
                }
            }
        } label: {
            Text(LocalizedStrings.saveBudgetLimitString)
                .frame(maxWidth: .infinity)
                .textStyle(.primaryButton(color: ThemeProvider(theme).colors.textColors.onHero.color))
        }
        .buttonStyle(.primary)
        .opacity(viewModel.canSave ? 1 : 0.4)
        .animation(.easeInOut(duration: 0.18), value: viewModel.canSave)
    }

    private var deleteBudgetButton: some View {
        Button {
            viewModel.onTapOfRemoveBudgetLimit()
        } label: {
            Text(LocalizedStrings.removeBudgetLimitString)
                .frame(maxWidth: .infinity)
                .textStyle(.primaryButton(color: ThemeProvider(theme).colors.textColors.danger.color))
        }
        .buttonStyle(.destructive)
    }
    
    private func createSectionTitle(with text: String) -> some View {
        Text(text)
            .textStyle(.overline(color: ThemeProvider(theme).colors.textColors.secondary.color))
    }
}

#if DEBUG
//#Preview {
//    MonthlyBudgetView(budgetDomain: nil)
//        .preferredTheme(.defaultTheme)
//        .environment(HomeViewModel(navigationHandler: ))
//}
#endif
