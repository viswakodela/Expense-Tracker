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
    @FocusState private var focusFieldState: AddExpenseBottomSheetViewModel.Field?

    init() {
        self._viewModel = State(initialValue: .init())
    }

    var body: some View {
        ZStack {
            ThemeProvider(theme).colors.backgroundColors.secondary.color
                .ignoresSafeArea()

            ScrollView {
                VStack(spacing: 20) {
                    if viewModel.showUnsavedWarning {
                        unsavedExpensesWarning
                            .transition(.move(edge: .top).combined(with: .opacity))
                    }
                    sheetTitleView
                    currencyInputField
                    categoryPicker
                    detailsSection
                    recurringSection
                }
                .padding(.horizontal, 20)
                .padding(.top, 30)
            }
            .safeAreaInset(edge: .bottom) {
                saveExpenseButton
                    .padding(.horizontal, 20)
            }
            .scrollDismissesKeyboard(.interactively)
            .onTapGesture {
                viewModel.focusField = nil
            }
//            .gesture(
//                DragGesture().onChanged { _ in
//                    focusField = nil
//                }
//            )
        }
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
            keyboardType: .decimalPad,
            actionOnReturnKey: {
                viewModel.focusField = .amount
            }
        )
        .focused($focusFieldState, equals: .amount)
        .onSubmit {
            focusFieldState = .merchant
        }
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
                isPresented: $viewModel.isDatePickerPresented,
                dateRange: viewModel.dateRange
            )
        }
    }

    private var merchantNameRow: some View {
        HStack(spacing: 12) {
            Image(systemName: SFSymbols.merchantSymbol)
                .resizable()
                .frame(width: 14, height: 14)
                .foregroundStyle(
                    !viewModel.merchantName.isEmpty
                    ? ThemeProvider(theme).colors.brandColors.active.color
                    : ThemeProvider(theme).colors.textColors.secondary.color
                )
                .animation(.easeInOut, value: !viewModel.merchantName.isEmpty)

            LimitedCharacterTextFieldView(
                text: $viewModel.merchantName,
                maxLength: 40,
                placeholder: LocalizedStrings.merchantNamePlaceholder,
                showDoneButton: true,
                actionOnReturnKey: {
                    viewModel.focusField = .notes
                }
            )
            .focused($focusFieldState, equals: .merchant)
            .submitLabel(viewModel.submitLabelOfKeyboard)
            .onSubmit {
                focusFieldState = .notes
            }

            .autocorrectionDisabled()

            if viewModel.merchantName.isEmpty {
                Text(LocalizedStrings.requiredLabel)
                    .textStyle(.caption(color: ThemeProvider(theme).colors.semanticColors.danger.color, bold: true))
                    .transition(.opacity)
            }
        }
    }

    private var notesEntryRow: some View {
        HStack(spacing: 12) {
            Image(systemName: SFSymbols.notesSymbol)
                .resizable()
                .frame(width: 12, height: 12)
                .foregroundStyle(
                    !viewModel.notes.isEmpty
                    ? ThemeProvider(theme).colors.brandColors.active.color
                    : ThemeProvider(theme).colors.textColors.secondary.color
                )
                .animation(.easeInOut, value: !viewModel.notes.isEmpty)
            LimitedCharacterTextFieldView(
                text: $viewModel.notes,
                maxLength: 40,
                placeholder: LocalizedStrings.notesTextViewPlaceholder,
                showDoneButton: true,
                actionOnReturnKey: {
                    viewModel.focusField = viewModel.canSave ? nil : .amount
                }
            )
            .focused($focusFieldState, equals: .notes)
            .submitLabel(viewModel.submitLabelOfKeyboard)
            .onSubmit {
                focusFieldState = nil
            }
        }
    }

    private var datePickerRow: some View {
        HStack(spacing: 12) {
            Image(systemName: SFSymbols.calendar(viewModel.dayIntigerForIcon))
                .resizable()
                .frame(width: 14, height: 14)
                .foregroundStyle(ThemeProvider(theme).colors.brandColors.active.color)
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

    // MARK: - Recurring Section

    private var recurringSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            createSectionTitle(with: LocalizedStrings.recurringSectionTitle)
            CardBase(
                elevation: .none,
                style: .custom(ThemeProvider(theme).colors.backgroundColors.primary.color),
                padding: .fourteen
            ) {
                VStack(alignment: .leading, spacing: 0) {
                    recurringToggleRow
                    if viewModel.isRecurring {
                        Divider()
                            .padding(.vertical, 4)
                        recurringFrequencyPicker
                    }
                }
                .animation(.easeInOut, value: viewModel.isRecurring)
            }
        }
    }

    private var recurringToggleRow: some View {
        HStack(spacing: 12) {
            Image(systemName: SFSymbols.recurringSymbol)
                .resizable()
                .scaledToFit()
                .frame(width: 14, height: 14)
                .foregroundStyle(
                    viewModel.isRecurring
                        ? ThemeProvider(theme).colors.brandColors.active.color
                        : ThemeProvider(theme).colors.textColors.secondary.color
                )
                .animation(.easeInOut, value: viewModel.isRecurring)
            Text(LocalizedStrings.recurringToggleLabel)
                .textStyle(.rowBody(color: ThemeProvider(theme).colors.textColors.primary.color))
            Spacer()
            Toggle("", isOn: Binding(
                get: { viewModel.isRecurring },
                set: { newValue in
                    viewModel.isRecurring = newValue
                    // Every time user toggles the Recurring toggle, reset the selected Date to now
                    // so that we can make sure the date will not be in incorrectly added.
                    viewModel.selectedDate = .now
                }
            ))
            .tint(ThemeProvider(theme).colors.brandColors.active.color)
            .labelsHidden()
        }
    }

    private var recurringFrequencyPicker: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(LocalizedStrings.recurringFrequencyLabel)
                .textStyle(.caption(color: ThemeProvider(theme).colors.textColors.secondary.color))
            CategoryGrid(
                items: RecurringFrequency.allCases,
                spacing: 8,
                selected: $viewModel.recurringFrequency
            )
            if let nextDate = viewModel.nextRecurringFrequencyDate {
                nextTransactionRow(date: nextDate)
                    .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .animation(.easeOut(duration: 0.22), value: viewModel.recurringFrequency)
    }

    private func nextTransactionRow(date: String) -> some View {
        HStack(spacing: 6) {
            Image(systemName: "calendar.circle")
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(ThemeProvider(theme).colors.brandColors.active.color)
            Text(LocalizedStrings.nextTransactionLabel)
                .textStyle(.caption(color: ThemeProvider(theme).colors.textColors.secondary.color))
            Text(date)
                .textStyle(.caption(color: ThemeProvider(theme).colors.textColors.primary.color, bold: true))
        }
        .padding(.horizontal, 4)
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
