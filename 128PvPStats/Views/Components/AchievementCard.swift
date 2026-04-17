//
//  AchievementCard.swift
//  128PvPStats
//

import SwiftUI

struct AchievementCard: View {
    let achievement: Achievement

    var body: some View {
        VStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: achievement.isAchieved
                                ? [Color.pvpVictory.opacity(0.55), Color.pvpEpic.opacity(0.2)]
                                : [Color.pvpEpic.opacity(0.4), Color.pvpBackground.opacity(0.6)],
                            center: .center,
                            startRadius: 0,
                            endRadius: 44
                        )
                    )
                    .frame(width: 72, height: 72)
                    .shadow(
                        color: achievement.isAchieved ? Color.pvpVictory.opacity(0.4) : Color.black.opacity(0.35),
                        radius: achievement.isAchieved ? 14 : 8,
                        y: 4
                    )

                Image(systemName: achievement.icon)
                    .font(.system(size: 30, weight: .semibold))
                    .foregroundColor(achievement.isAchieved ? .pvpVictory : .gray)
                    .shadow(color: achievement.isAchieved ? Color.pvpVictory.opacity(0.55) : .clear, radius: 6, y: 0)
            }

            Text(achievement.name)
                .font(.headline)
                .foregroundColor(achievement.isAchieved ? .white : .gray)
                .multilineTextAlignment(.center)
                .shadow(color: .black.opacity(0.35), radius: 2, y: 1)

            Text(achievement.description)
                .font(.caption)
                .foregroundColor(Color.white.opacity(0.45))
                .multilineTextAlignment(.center)

            if achievement.isAchieved, let achievedAt = achievement.achievedAt {
                Text(formattedShortDate(achievedAt))
                    .font(.caption2.weight(.semibold))
                    .foregroundColor(.pvpVictory)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: PvPTheme.cardRadius, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: achievement.isAchieved
                            ? [Color.pvpVictory.opacity(0.22), Color.pvpEpic.opacity(0.38)]
                            : [Color.pvpEpic.opacity(0.35), Color.pvpBackground.opacity(0.9)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        )
        .overlay(
            RoundedRectangle(cornerRadius: PvPTheme.cardRadius, style: .continuous)
                .strokeBorder(
                    LinearGradient(
                        colors: achievement.isAchieved
                            ? [Color.pvpVictory.opacity(0.85), Color.pvpInterface.opacity(0.35)]
                            : [Color.pvpInterface.opacity(0.4), Color.pvpEpic.opacity(0.25)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: achievement.isAchieved ? 1.5 : 1
                )
        )
        .pvpCardShadow(achievement.isAchieved ? PvPTheme.Shadow.glowVictory : PvPTheme.Shadow.soft)
    }
}
