//
//  MatchCard.swift
//  128PvPStats
//

import SwiftUI

struct MatchCard: View {
    let match: Match

    private var borderGradient: LinearGradient {
        LinearGradient(
            colors: match.result == .victory
                ? [Color.pvpVictory.opacity(0.75), Color.pvpInterface.opacity(0.35)]
                : [Color.pvpInterface.opacity(0.65), Color.pvpEpic.opacity(0.5)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                ZStack {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [Color.pvpInterface.opacity(0.45), Color.pvpEpic.opacity(0.35)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 44, height: 44)
                    Image(systemName: match.gameMode.icon)
                        .foregroundColor(.white)
                        .font(.title3)
                }
                .shadow(color: Color.pvpInterface.opacity(0.25), radius: 8, y: 4)

                VStack(alignment: .leading, spacing: 4) {
                    Text(match.gameMode.rawValue)
                        .foregroundColor(.white)
                        .font(.headline)
                        .shadow(color: .black.opacity(0.35), radius: 2, y: 1)

                    Text(formattedDateTime(match.date))
                        .font(.caption)
                        .foregroundColor(Color.white.opacity(0.45))
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 6) {
                    Text(match.result.rawValue)
                        .font(.caption.weight(.semibold))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(
                            Capsule()
                                .fill(
                                    LinearGradient(
                                        colors: [
                                            match.result.color.opacity(0.45),
                                            match.result.color.opacity(0.15)
                                        ],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                        )
                        .foregroundColor(match.result.color)
                        .overlay(
                            Capsule()
                                .strokeBorder(match.result.color.opacity(0.5), lineWidth: 1)
                        )

                    if match.ratingChange != 0 {
                        Text("\(match.ratingChange > 0 ? "+" : "")\(match.ratingChange)")
                            .font(.caption.weight(.medium))
                            .foregroundColor(match.ratingChange > 0 ? .pvpVictory : .pvpInterface)
                            .shadow(color: (match.ratingChange > 0 ? Color.pvpVictory : Color.pvpInterface).opacity(0.35), radius: 4, y: 1)
                    }
                }
            }

            HStack {
                Label("\(match.myStats.kills) / \(match.myStats.deaths) / \(match.myStats.assists)", systemImage: "bolt.fill")
                    .font(.caption.weight(.medium))
                    .foregroundColor(.pvpVictory)
                    .shadow(color: Color.pvpVictory.opacity(0.25), radius: 4, y: 1)

                Spacer()

                Text("\(match.duration / 60) min")
                    .font(.caption)
                    .foregroundColor(Color.white.opacity(0.45))
            }

            Text("vs \(match.opponentName)")
                .font(.caption)
                .foregroundColor(Color.white.opacity(0.45))
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: PvPTheme.cardRadius, style: .continuous)
                .fill(PvPTheme.Gradients.cardElevated)
        )
        .overlay(
            RoundedRectangle(cornerRadius: PvPTheme.cardRadius, style: .continuous)
                .strokeBorder(borderGradient, lineWidth: 1.5)
        )
        .pvpCardShadow(PvPTheme.Shadow.card)
    }
}
