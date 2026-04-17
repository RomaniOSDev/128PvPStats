//
//  StatCard.swift
//  128PvPStats
//

import SwiftUI

struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    let cardColor: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [color.opacity(0.45), color.opacity(0.12)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 32, height: 32)
                    Image(systemName: icon)
                        .font(.subheadline.weight(.semibold))
                        .foregroundColor(color)
                }

                Text(title)
                    .foregroundColor(Color.white.opacity(0.55))
                    .font(.caption)
            }

            Text(value)
                .foregroundColor(.white)
                .font(.title2)
                .bold()
                .shadow(color: .black.opacity(0.35), radius: 2, y: 1)
        }
        .padding(14)
        .frame(width: 148, alignment: .leading)
        .background(
            ZStack {
                RoundedRectangle(cornerRadius: PvPTheme.cardRadiusSmall, style: .continuous)
                    .fill(PvPTheme.Gradients.cardElevated)
                RoundedRectangle(cornerRadius: PvPTheme.cardRadiusSmall, style: .continuous)
                    .fill(cardColor.opacity(0.28))
            }
        )
        .overlay(
            RoundedRectangle(cornerRadius: PvPTheme.cardRadiusSmall, style: .continuous)
                .strokeBorder(
                    LinearGradient(
                        colors: [
                            Color.white.opacity(0.2),
                            color.opacity(0.45),
                            Color.pvpBackground.opacity(0.5)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
        )
        .pvpCardShadow(PvPTheme.Shadow.soft)
    }
}
