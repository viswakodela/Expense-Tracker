//
//  TwoColumnGrid.swift
//  MobileDesignSystem
//

import SwiftUI

/// A container that lays out its content into two equal-width columns.
public struct TwoColumnGrid<Content: View>: View {

    private let spacing: CGFloat
    private let content: Content

    /// - Parameters:
    ///   - spacing: Spacing between the columns and between rows.
    ///   - content: The views to distribute across the two columns.
    public init(spacing: CGFloat = 14, @ViewBuilder content: () -> Content) {
        self.spacing = spacing
        self.content = content()
    }

    public var body: some View {
        LazyVGrid(
            columns: [
                GridItem(.flexible(), spacing: spacing),
                GridItem(.flexible())
            ],
            spacing: spacing
        ) {
            content
        }
    }
}
