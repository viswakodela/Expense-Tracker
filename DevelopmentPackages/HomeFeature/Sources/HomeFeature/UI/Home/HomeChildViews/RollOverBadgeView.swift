//
//  RollOverBadgeView.swift
//  HomeFeature
//
//  Created by Viswa Kodela on 2026-05-03.
//

import SwiftUI
import MobileDesignSystem

struct RollOverBadgeView: View {

    let icon: String
    let text: String
    let foregroundColor: Color
    let backgroundColor: Color

    var body: some View {
        HStack(spacing: 5) {
            Image(systemName: icon)
                .textStyle(.overline(color: foregroundColor))
            Text(text)
                .textStyle(.tabLabel(color: foregroundColor))
                .fixedSize(horizontal: true, vertical: false)
        }
        .foregroundStyle(foregroundColor)
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(backgroundColor)
        .clipShape(.capsule)
        .overlay {
            Capsule()
                .stroke(foregroundColor.opacity(0.35), lineWidth: 1)
        }
    }
}

#if DEBUG
#Preview {
    VStack(spacing: 12) {
        RollOverBadgeView(
            icon: "repeat",
            text: "+$200 rolled over from March",
            foregroundColor: Color(red: 0.3, green: 0.85, blue: 0.5),
            backgroundColor: Color(red: 0.3, green: 0.85, blue: 0.5).opacity(0.2)
        )
        RollOverBadgeView(
            icon: "repeat",
            text: "-$50 from March",
            foregroundColor: .orange,
            backgroundColor: Color.orange.opacity(0.2)
        )
        RollOverBadgeView(
            icon: "repeat",
            text: "Nothing to roll over from March",
            foregroundColor: .gray,
            backgroundColor: Color.gray.opacity(0.2)
        )
    }
    .padding()
    .background(Color(red: 0.1, green: 0.15, blue: 0.12))
}
#endif // DEBUG
