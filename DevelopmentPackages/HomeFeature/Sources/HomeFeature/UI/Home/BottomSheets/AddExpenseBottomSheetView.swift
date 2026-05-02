//
//  AddExpenseBottomSheetView.swift
//  HomeFeature
//
//  Created by Viswa Kodela on 2026-05-01.
//

import SwiftUI
import MobileDesignSystem

struct AddExpenseBottomSheetView: View {
    typealias LocalizedStrings = AddExpenseBottomSheetViewModel.LocalizedString
    typealias SFSymbols = AddExpenseBottomSheetViewModel.SFSymbols

    @Environment(\.preferredTheme) private var theme: Theme
    @Environment(HomeViewModel.self) private var parentViewModel: HomeViewModel
    @State private var viewModel: AddExpenseBottomSheetViewModel
    @FocusState private var isTexFieldFocused: Bool

    init() {
        self._viewModel = State(initialValue: .init())
    }

    var body: some View {
        ZStack {
            ThemeProvider(theme).colors.backgroundColors.secondary.color
                .ignoresSafeArea()
            ScrollView {
                VStack {
                    sheetTitleView
                    currencyInputField
                        .padding(.bottom, 16)
                    categoryPicker
                        .padding(.bottom, 16)
                    detailsSection
                }
                .padding(.horizontal, 20)
            }
            .padding(.top, 30)
            .scrollDismissesKeyboard(.interactively)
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

    private var sheetTitleView: some View {
        HStack(alignment: .center) {
            Text(LocalizedStrings.sheetTitle)
                .textStyle(.pageTitle(color: ThemeProvider(theme).colors.textColors.primary.color))
            Spacer()
            Button {
                parentViewModel.dismissBottomSheet()
            } label: {
                Image(systemName: SFSymbols.xmarkSymbol)
                    .padding(4)
                    .frame(width: 36, height: 36)
                    .background(ThemeProvider(theme).colors.backgroundColors.tertiary.color)
                    .foregroundStyle(.gray)
                    .clipShape(.circle)
                    .contentShape(Rectangle())
            }
        }
    }

    private var currencyInputField: some View {
        CurrencyInputField(
            infoTitle: LocalizedStrings.textFieldInfoText,
            value: $viewModel.expenseAmount,
            isTextFieldFocused: $isTexFieldFocused,
            validators: [CurrencyInputFieldValidator()],
            placeholderString: LocalizedStrings.expenseTextFieldPlaceholder,
            keyboardType: .decimalPad
        )
    }

    private var categoryPicker: some View {
        VStack(alignment: .leading) {
            createSectionTitle(with: LocalizedStrings.categorySectionTitle)
            CategoryGrid(items: viewModel.categories, spacing: 10, selected: $viewModel.selectedCategory)
        }
    }

    private var detailsSection: some View {
        VStack(alignment: .leading) {
            createSectionTitle(with: LocalizedStrings.detailsSectionTitle)
            CardBase(
                elevation: .none,
                style: .custom(ThemeProvider(theme).colors.backgroundColors.primary.color)
            ) {
                VStack(alignment: .leading) {
                    HStack(alignment: .lastTextBaseline, spacing: 12) {
                        Image(systemName: SFSymbols.notesSymbol)
                            .resizable()
                            .frame(width: 12, height: 12)
                            .foregroundStyle(ThemeProvider(theme).colors.textColors.link.color)
                        LimitedCharacterTextFieldView(text: $viewModel.notes, maxLength: 40, placeholder: viewModel.notesPlaceholder)
                    }

                    Divider()
 
                }
            }
        }
    }

    private func createSectionTitle(with text: String) -> some View {
        Text(text)
            .textStyle(.overline(color: ThemeProvider(theme).colors.textColors.secondary.color))
    }
}

#Preview {
    AddExpenseBottomSheetView()
        .preferredTheme(.defaultTheme)
        .environment(HomeViewModel())
}
