//
//  InfoBox.swift
//  128PvPStats
//

import SwiftUI

struct InfoBox: View {
    let title: String
    let value: String
    let icon: String
    let color: Color

    var body: some View {
        VStack(spacing: 10) {
            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [color.opacity(0.55), color.opacity(0.08)],
                            center: .center,
                            startRadius: 0,
                            endRadius: 28
                        )
                    )
                    .frame(width: 48, height: 48)
                    .shadow(color: color.opacity(0.35), radius: 8, y: 3)

                Image(systemName: icon)
                    .foregroundColor(color)
                    .font(.title2)
            }

            Text(value)
                .font(.headline)
                .foregroundColor(.white)
                .multilineTextAlignment(.center)
                .shadow(color: .black.opacity(0.35), radius: 2, y: 1)

            Text(title)
                .font(.caption)
                .foregroundColor(Color.white.opacity(0.45))
        }
        .padding(14)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: PvPTheme.cardRadiusSmall, style: .continuous)
                .fill(PvPTheme.Gradients.cardElevated)
        )
        .overlay(
            RoundedRectangle(cornerRadius: PvPTheme.cardRadiusSmall, style: .continuous)
                .strokeBorder(
                    LinearGradient(
                        colors: [
                            color.opacity(0.55),
                            Color.pvpInterface.opacity(0.2),
                            Color.pvpBackground.opacity(0.6)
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
