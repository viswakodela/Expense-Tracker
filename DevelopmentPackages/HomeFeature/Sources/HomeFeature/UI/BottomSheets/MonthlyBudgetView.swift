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
    @FocusState private var isTexFieldFocused: Bool
    @State private var viewModel: MonthlyBudgetViewModel = .init()
    private typealias LocalizedStrings = MonthlyBudgetViewModel.LocalizedStrings
    
    var body: some View {
        ZStack {
            ThemeProvider(theme).colors.backgroundColors.secondary.color
                .ignoresSafeArea()
            ScrollView {
                VStack(spacing: 8) {
                    screenTitle
                    screenSubtitle
                    currencyInputField
                        .padding(.bottom, 16)
                    montlyPresetOptionsView
                    Spacer()
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 30)
            .contentShape(Rectangle())
            .onTapGesture {
                isTexFieldFocused = false
            }
            .onChange(of: viewModel.amount) { _, amount in
                viewModel.invalidatePresetSelectionIfneeded(amount: amount ?? .zero)
            }
            .gesture(
                DragGesture().onChanged { _ in
                    isTexFieldFocused = false
                }
            )
        }
    }
    
    private var screenTitle: some View {
        HStack(alignment: .center) {
            Text(LocalizedStrings.screenTitle)
                .textStyle(.pageTitle(color: ThemeProvider(theme).colors.textColors.primary.color))
            Spacer()
            Button {
                parentViewModel.dismissBottomSheet()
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
            keyboardType: .decimalPad,
            actionOnFocus: { isFocused in
            }
        )
    }
    
    private var montlyPresetOptionsView: some View {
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
    
    private func createSectionTitle(with text: String) -> some View {
        Text(text)
            .textStyle(.overline(color: ThemeProvider(theme).colors.textColors.secondary.color))
    }
}

#Preview {
    MonthlyBudgetView()
        .environment(HomeViewModel())
}
