//
//  PvPTheme.swift
//  128PvPStats
//

import SwiftUI

enum PvPTheme {
    enum Gradients {
        static let screenTopGlow = LinearGradient(
            colors: [
                Color.pvpEpic.opacity(0.55),
                Color.pvpInterface.opacity(0.18),
                Color.clear
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )

        static let screenBottomAccent = LinearGradient(
            colors: [
                Color.clear,
                Color.pvpVictory.opacity(0.14),
                Color.pvpInterface.opacity(0.08)
            ],
            startPoint: .center,
            endPoint: .bottom
        )

        static let cardElevated = LinearGradient(
            colors: [
                Color.pvpEpic.opacity(0.65),
                Color.pvpBackground.opacity(0.94)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )

        static let cardVictoryTint = LinearGradient(
            colors: [
                Color.pvpVictory.opacity(0.35),
                Color.pvpEpic.opacity(0.45)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )

        static let cardInterfaceTint = LinearGradient(
            colors: [
                Color.pvpInterface.opacity(0.32),
                Color.pvpEpic.opacity(0.5)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )

        static let rimLight = LinearGradient(
            colors: [
                Color.white.opacity(0.22),
                Color.white.opacity(0.04),
                Color.clear
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )

        static let victoryButton = LinearGradient(
            colors: [
                Color.pvpVictory,
                Color.pvpVictory.opacity(0.72)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )

        static let vsBadge = LinearGradient(
            colors: [
                Color.pvpVictory.opacity(0.95),
                Color.pvpEpic.opacity(0.9)
            ],
            startPoint: .top,
            endPoint: .bottom
        )

        static let titleShine = LinearGradient(
            colors: [
                Color.pvpVictory,
                Color.pvpVictory.opacity(0.75),
                Color.pvpInterface.opacity(0.85)
            ],
            startPoint: .leading,
            endPoint: .trailing
        )
    }

    enum Shadow {
        static let card = (color: Color.black.opacity(0.45), radius: CGFloat(14), y: CGFloat(8))
        static let soft = (color: Color.black.opacity(0.35), radius: CGFloat(10), y: CGFloat(5))
        static let glowVictory = (color: Color.pvpVictory.opacity(0.35), radius: CGFloat(16), y: CGFloat(4))
        static let glowInterface = (color: Color.pvpInterface.opacity(0.28), radius: CGFloat(12), y: CGFloat(4))
    }

    static let cardRadius: CGFloat = 16
    static let cardRadiusSmall: CGFloat = 12
}

// MARK: - Screen backdrop

struct PVPScreenBackdrop: View {
    var body: some View {
        ZStack {
            Color.pvpBackground

            PvPTheme.Gradients.screenTopGlow

            RadialGradient(
                colors: [
                    Color.pvpInterface.opacity(0.2),
                    Color.clear
                ],
                center: UnitPoint(x: 0.9, y: 0.08),
                startRadius: 0,
                endRadius: 320
            )

            RadialGradient(
                colors: [
                    Color.pvpVictory.opacity(0.12),
                    Color.clear
                ],
                center: UnitPoint(x: 0.1, y: 0.92),
                startRadius: 0,
                endRadius: 280
            )

            PvPTheme.Gradients.screenBottomAccent
        }
        .ignoresSafeArea()
    }
}

extension View {
    func pvpCardShadow(_ style: (color: Color, radius: CGFloat, y: CGFloat) = PvPTheme.Shadow.card) -> some View {
        shadow(color: style.color, radius: style.radius, x: 0, y: style.y)
    }

    func pvpInnerRim(cornerRadius: CGFloat = PvPTheme.cardRadius) -> some View {
        overlay(
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .strokeBorder(PvPTheme.Gradients.rimLight, lineWidth: 1)
                .blendMode(.screen)
                .opacity(0.85)
        )
    }

    func pvpStrokeBorder(
        _ colors: [Color],
        cornerRadius: CGFloat = PvPTheme.cardRadius,
        lineWidth: CGFloat = 1
    ) -> some View {
        overlay(
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .strokeBorder(
                    LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing),
                    lineWidth: lineWidth
                )
        )
    }
}
