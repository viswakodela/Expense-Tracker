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
    
    var body: some View {
        ZStack {
            ThemeProvider(theme).colors.backgroundColors.secondary.color
                .ignoresSafeArea()
            ScrollView {
                VStack(spacing: 8) {
                    screenTitle
                    screenSubtitle
                    currencyInputField
                    Spacer()
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 30)
            .contentShape(Rectangle())
            .onTapGesture {
                isTexFieldFocused = false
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
            Text(viewModel.screenTitle)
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
        Text(viewModel.screenSubtitle)
            .textStyle(.fieldLabel(color: ThemeProvider(theme).colors.textColors.secondary.color))
    }
    
    private var currencyInputField: some View {
        CurrencyInputField(
            infoTitle: viewModel.infoText,
            value: $viewModel.amount,
            isTextFieldFocused: $isTexFieldFocused,
            validators: [CurrencyInputFieldValidator()],
            placeholderString: viewModel.textFieldPlaceholder,
            helperText: viewModel.helperText,
            keyboardType: .decimalPad
        ) { value, text in
            print(value, text)
        } actionOnReturnKey: {
            print("KeyBoard returned")
        }
    }
}

#Preview {
    MonthlyBudgetView()
        .environment(HomeViewModel())
}
