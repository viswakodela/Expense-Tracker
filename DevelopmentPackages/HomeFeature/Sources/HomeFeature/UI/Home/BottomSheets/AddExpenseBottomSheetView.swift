//
//  AddExpenseBottomSheetView.swift
//  HomeFeature
//
//  Created by Viswa Kodela on 2026-05-01.
//

import SwiftUI
import MobileDesignSystem
import ExpenseTrackerCore

struct AddExpenseBottomSheetView: View {
    typealias LocalizedStrings = AddExpenseBottomSheetViewModel.LocalizedString
    typealias SFSymbols = AddExpenseBottomSheetViewModel.SFSymbols

    @Environment(\.preferredTheme) private var theme: Theme
    @Environment(HomeViewModel.self) private var parentViewModel: HomeViewModel
    @Environment(\.appDataDependencies) private var appDataDependencies: AppDataDependencies?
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
                    if viewModel.showUnsavedWarning {
                        unsavedExpensesWarning
                            .transition(.move(edge: .top).combined(with: .opacity))
                            .padding(.bottom, 16)
                    }

                    sheetTitleView
                    currencyInputField
                        .padding(.bottom, 16)
                    categoryPicker
                        .padding(.bottom, 16)
                    detailsSection
                        .padding(.bottom, 16)
                    saveExpenseButton
                }
                .padding(.horizontal, 20)
                .padding(.top, 30)
            }
            .scrollDismissesKeyboard(.interactively)
            .onTapGesture {
                isTexFieldFocused = false
            }
            .gesture(
                DragGesture().onChanged { _ in
                    isTexFieldFocused = false
                }
            )
        }
        .offset(y: viewModel.bounceOffset)
        .interactiveDismissDisabled(viewModel.hasUnsavedChanges)
        .background(
            SheetDismissAttemptDetector {
                viewModel.handleDismissAttempt()
            }
        )
        .onAppear {
            viewModel.injectDataDependencies(appDataDependencies)
        }
    }

    // MARK: - Sheet Title

    private var sheetTitleView: some View {
        HStack(alignment: .center) {
            Text(LocalizedStrings.sheetTitle)
                .textStyle(.sheetTitle(color: ThemeProvider(theme).colors.textColors.primary.color))
            Spacer()
            Button {
                if viewModel.handleDismissAttempt() {
                    Task {
                        await parentViewModel.dismissBottomSheet(withRefresh: false)
                    }
                }
            } label: {
                Image(systemName: SFSymbols.xmarkSymbol)
                    .font(.system(size: 26, weight: .regular))
                    .foregroundStyle(ThemeProvider(theme).colors.textColors.tertiary.color)
            }
        }
    }

    // MARK: Unsaved Expenses Banner warning
    private var unsavedExpensesWarning: some View {
        UnsavedChangesWarningView(
            pills: viewModel.unsavedPills,
            onKeepEditing: {
                withAnimation(.easeOut(duration: 0.18)) {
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

    // MARK: - Amount Input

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

    // MARK: - Category Picker

    private var categoryPicker: some View {
        VStack(alignment: .leading) {
            createSectionTitle(with: LocalizedStrings.categorySectionTitle)
            CategoryGrid(
                items: viewModel.categories,
                spacing: 10,
                selected: Binding(
                    get: { viewModel.selectedCategory },
                    set: { newValue in
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                            viewModel.selectedCategory = newValue
                        }
                    }
                )
            )
        }
    }

    // MARK: - Details Section

    private var detailsSection: some View {
        VStack(alignment: .leading) {
            createSectionTitle(with: LocalizedStrings.detailsSectionTitle)
            CardBase(
                elevation: .none,
                style: .custom(ThemeProvider(theme).colors.backgroundColors.primary.color),
                padding: .fourteen
            ) {
                VStack(alignment: .leading) {
                    merchantNameRow
                    Divider()
                    notesEntryRow
                    Divider()
                    datePickerRow
                }
            }
        }
        .sheet(isPresented: $viewModel.isDatePickerPresented) {
            DatePickerSheet(
                selectedDate: $viewModel.selectedDate,
                isPresented: $viewModel.isDatePickerPresented
            )
        }
    }

    private var merchantNameRow: some View {
        HStack(spacing: 12) {
            Image(systemName: SFSymbols.merchantSymbol)
                .resizable()
                .frame(width: 14, height: 14)
                .foregroundStyle(
                    viewModel.merchantNameTouched && viewModel.merchantName.isEmpty
                        ? ThemeProvider(theme).colors.semanticColors.danger.color
                        : ThemeProvider(theme).colors.textColors.link.color
                )
            LimitedCharacterTextFieldView(
                text: $viewModel.merchantName,
                maxLength: 40,
                placeholder: LocalizedStrings.merchantNamePlaceholder,
                showDoneButton: true
            )
                .autocorrectionDisabled()
            if viewModel.merchantNameTouched && viewModel.merchantName.isEmpty {
                Text(LocalizedStrings.requiredLabel)
                    .textStyle(.caption(color: ThemeProvider(theme).colors.semanticColors.danger.color, bold: true))
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.18), value: viewModel.merchantNameTouched)
    }

    private var notesEntryRow: some View {
        HStack(spacing: 12) {
            Image(systemName: SFSymbols.notesSymbol)
                .resizable()
                .frame(width: 12, height: 12)
                .tint(ThemeProvider(theme).colors.textColors.link.color)
            LimitedCharacterTextFieldView(
                text: $viewModel.notes,
                maxLength: 40,
                placeholder: viewModel.notesPlaceholder,
                showDoneButton: true
            )
        }
    }

    private var datePickerRow: some View {
        HStack(spacing: 12) {
            Image(systemName: SFSymbols.calendar(viewModel.dayIntigerForIcon))
                .resizable()
                .frame(width: 14, height: 14)
                .tint(ThemeProvider(theme).colors.textColors.link.color)
            Button {
                viewModel.isDatePickerPresented = true
            } label: {
                Text(viewModel.selectedDate, style: .date)
                    .textStyle(.rowBody(color: ThemeProvider(theme).colors.textColors.primary.color))
            }
        }
        .padding(.vertical, 4)
    }

    // MARK: - Save Button

    private var saveExpenseButton: some View {
        Button {
            Task {
                let saved = await viewModel.onTapOfSaveExpense()
                if saved {
                    await parentViewModel.dismissBottomSheet()
                }
            }
        } label: {
            Text(LocalizedStrings.saveExpensesButtonText)
                .frame(maxWidth: .infinity)
                .textStyle(.primaryButton(color: ThemeProvider(theme).colors.textColors.onHero.color))
        }
        .buttonStyle(.primary)
        .opacity(viewModel.canSave ? 1.0 : 0.4)
        .animation(.easeInOut(duration: 0.18), value: viewModel.canSave)
    }

    // MARK: - Helpers

    private func createSectionTitle(with text: String) -> some View {
        Text(text)
            .textStyle(.overline(color: ThemeProvider(theme).colors.textColors.secondary.color))
    }
}

// MARK: - Preview
#Preview {
    AddExpenseBottomSheetView()
        .preferredTheme(.defaultTheme)
        .environment(HomeViewModel())
}
