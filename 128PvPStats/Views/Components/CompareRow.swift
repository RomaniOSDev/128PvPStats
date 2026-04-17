//
//  CompareRow.swift
//  128PvPStats
//

import SwiftUI

struct CompareRow: View {
    let title: String
    let left: String
    let right: String
    let leftColor: Color
    let rightColor: Color

    var body: some View {
        HStack {
            Text(title)
                .foregroundColor(Color.white.opacity(0.45))
                .font(.subheadline.weight(.medium))
                .frame(width: 100, alignment: .leading)

            Spacer()

            Text(left)
                .foregroundColor(leftColor)
                .font(.subheadline.weight(.bold))
                .shadow(color: leftColor.opacity(0.35), radius: 4, y: 1)

            Text("vs")
                .font(.caption.weight(.bold))
                .foregroundColor(Color.white.opacity(0.35))
                .padding(.horizontal, 12)

            Text(right)
                .foregroundColor(rightColor)
                .font(.subheadline.weight(.bold))
                .shadow(color: rightColor.opacity(0.35), radius: 4, y: 1)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: PvPTheme.cardRadiusSmall, style: .continuous)
                .fill(PvPTheme.Gradients.cardElevated)
        )
        .overlay(
            RoundedRectangle(cornerRadius: PvPTheme.cardRadiusSmall, style: .continuous)
                .strokeBorder(
                    LinearGradient(
                        colors: [
                            Color.pvpInterface.opacity(0.35),
                            Color.pvpVictory.opacity(0.15),
                            Color.pvpBackground.opacity(0.5)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
        )
        .shadow(color: Color.black.opacity(0.35), radius: 8, y: 4)
    }
}
