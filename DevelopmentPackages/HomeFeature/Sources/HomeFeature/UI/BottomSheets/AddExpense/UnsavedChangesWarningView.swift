//
//  UnsavedChangesWarningView.swift
//  HomeFeature
//
//  Created by Viswa Kodela on 2026-05-07.
//

import SwiftUI
import MobileDesignSystem

struct UnsavedChangesWarningView: View {
    typealias LocalizedStrings = AddExpenseBottomSheetViewModel.LocalizedString

    let pills: [UnsavedPill]
    let onKeepEditing: () -> Void
    let onDiscard: () -> Void

    @Environment(\.preferredTheme) private var theme: Theme

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 10) {
                ZStack {
                    RoundedRectangle(cornerRadius: 10)
                        .fill(ThemeProvider(theme).colors.semanticColors.warning.color.opacity(0.15))
                        .frame(width: 32, height: 32)
                    Text("⚠️")
                        .font(.system(size: 16))
                }
                VStack(alignment: .leading, spacing: 1) {
                    Text(LocalizedStrings.unsavedWarningTitle)
                        .textStyle(.rowLabel(color: ThemeProvider(theme).colors.textColors.onHero.color))
                    Text(LocalizedStrings.unsavedWarningSubtitle)
                        .textStyle(.caption(color: ThemeProvider(theme).colors.textColors.onHeroFaint.color))
                }
                Spacer()
            }

            if !pills.isEmpty {
                WrappingHStack(pills, spacing: 6, rowSpacing: 4) { pill in
                    HStack(spacing: 5) {
                        Circle()
                            .fill(pill.color)
                            .frame(width: 6, height: 6)
                        Text(pill.label)
                            .textStyle(.caption(
                                color: ThemeProvider(theme).colors.textColors.onHeroMuted.color,
                                bold: true
                            ))
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(Color.white.opacity(0.10))
                    .clipShape(Capsule())
                }
            }

            HStack(spacing: 8) {
                Button(LocalizedStrings.discardLabel, action: onDiscard)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(ThemeProvider(theme).colors.semanticColors.danger.color)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .background(ThemeProvider(theme).colors.semanticColors.danger.color.opacity(0.15))
                    .clipShape(RoundedRectangle(cornerRadius: 10))

                Button(LocalizedStrings.keepEditingLabel, action: onKeepEditing)
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(ThemeProvider(theme).colors.textColors.onHero.color)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .background(ThemeProvider(theme).colors.brandColors.active.color)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                    .shadow(color: ThemeProvider(theme).colors.brandColors.active.color.opacity(0.4), radius: 8, y: 4)
            }
        }
        .padding(16)
        .background(ThemeProvider(theme).colors.backgroundColors.hero.color)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: Color.black.opacity(0.3), radius: 16, y: 8)
    }
}

struct UnsavedPill: Identifiable, Hashable, Sendable {
    let id: UUID
    let label: String
    let color: Color

    init(label: String, color: Color) {
        self.id = UUID()
        self.label = label
        self.color = color
    }

    static func == (lhs: UnsavedPill, rhs: UnsavedPill) -> Bool { lhs.id == rhs.id }
    func hash(into hasher: inout Hasher) { hasher.combine(id) }
}
