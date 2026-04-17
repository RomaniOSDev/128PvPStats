//
//  StatsView.swift
//  128PvPStats
//

import Charts
import SwiftUI

struct StatsView: View {
    @ObservedObject var viewModel: PvPStatsViewModel

    var body: some View {
        NavigationStack {
            ZStack {
                PVPScreenBackdrop()

                ScrollView {
                    VStack(alignment: .leading, spacing: 22) {
                        Text("Statistics")
                            .font(.largeTitle)
                            .bold()
                            .foregroundStyle(PvPTheme.Gradients.titleShine)
                            .shadow(color: Color.black.opacity(0.45), radius: 6, y: 3)
                            .padding(.horizontal, 4)

                        playerPicker
                            .padding(.horizontal, 4)

                        if let player = viewModel.selectedPlayer {
                            statsGrid(player: player)
                            modeBreakdown
                            ratingHistoryChart(player: player)
                        } else {
                            Text("Choose a player to see statistics.")
                                .foregroundColor(Color.white.opacity(0.45))
                                .padding()
                                .frame(maxWidth: .infinity)
                                .background(
                                    RoundedRectangle(cornerRadius: PvPTheme.cardRadius, style: .continuous)
                                        .fill(PvPTheme.Gradients.cardElevated)
                                )
                                .overlay(
                                    RoundedRectangle(cornerRadius: PvPTheme.cardRadius, style: .continuous)
                                        .strokeBorder(Color.pvpInterface.opacity(0.25), lineWidth: 1)
                                )
                                .pvpCardShadow(PvPTheme.Shadow.soft)
                                .padding(.horizontal, 4)
                        }
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 18)
                }
            }
            .navigationBarHidden(true)
        }
    }

    private var playerPicker: some View {
        Menu {
            ForEach(viewModel.players) { player in
                Button(player.name) {
                    viewModel.selectedPlayer = player
                }
            }
        } label: {
            HStack {
                Image(systemName: "person.crop.circle.fill")
                    .font(.title2)
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.pvpInterface, .pvpEpic],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .shadow(color: Color.pvpInterface.opacity(0.35), radius: 6, y: 2)

                Text(viewModel.selectedPlayer?.name ?? "Choose player")
                    .foregroundColor(.white)
                    .font(.title3.weight(.semibold))

                Spacer()

                Image(systemName: "chevron.down.circle.fill")
                    .foregroundColor(.pvpVictory)
                    .font(.title3)
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: PvPTheme.cardRadius, style: .continuous)
                    .fill(PvPTheme.Gradients.cardElevated)
            )
            .overlay(
                RoundedRectangle(cornerRadius: PvPTheme.cardRadius, style: .continuous)
                    .strokeBorder(
                        LinearGradient(
                            colors: [.pvpInterface.opacity(0.55), .pvpVictory.opacity(0.25)],
                            startPoint: .leading,
                            endPoint: .trailing
                        ),
                        lineWidth: 1
                    )
            )
            .pvpCardShadow(PvPTheme.Shadow.card)
        }
    }

    @ViewBuilder
    private func statsGrid(player: Player) -> some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 14) {
            StatCard(
                title: "Total matches",
                value: "\(player.totalMatches)",
                icon: "list.bullet",
                color: .pvpInterface,
                cardColor: .pvpEpic.opacity(0.35)
            )

            StatCard(
                title: "Win rate",
                value: String(format: "%.1f%%", player.winRate),
                icon: "chart.line.uptrend.xyaxis",
                color: .pvpVictory,
                cardColor: .pvpEpic.opacity(0.35)
            )

            StatCard(
                title: "K/D",
                value: String(format: "%.2f", player.kdRatio),
                icon: "bolt.fill",
                color: .pvpVictory,
                cardColor: .pvpEpic.opacity(0.35)
            )

            StatCard(
                title: "Peak rating",
                value: "\(player.peakRating)",
                icon: "star.fill",
                color: .pvpVictory,
                cardColor: .pvpEpic.opacity(0.35)
            )
        }
    }

    private var modeBreakdown: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 8) {
                Capsule()
                    .fill(PvPTheme.Gradients.victoryButton)
                    .frame(width: 4, height: 18)
                    .shadow(color: Color.pvpVictory.opacity(0.45), radius: 6, y: 2)

                Text("Stats by mode")
                    .font(.headline)
                    .foregroundColor(.white)
                    .shadow(color: .black.opacity(0.35), radius: 2, y: 1)
            }

            if viewModel.gameModeStats.isEmpty {
                Text("No matches recorded.")
                    .font(.caption)
                    .foregroundColor(Color.white.opacity(0.45))
            } else {
                ForEach(viewModel.gameModeStats) { stat in
                    HStack {
                        ZStack {
                            Circle()
                                .fill(Color.pvpInterface.opacity(0.25))
                                .frame(width: 36, height: 36)
                            Image(systemName: stat.icon)
                                .foregroundColor(.pvpInterface)
                        }

                        Text(stat.name)
                            .foregroundColor(.white)
                            .font(.subheadline.weight(.medium))

                        Spacer()

                        Text("\(stat.wins)-\(stat.losses)")
                            .foregroundColor(.pvpVictory)
                            .font(.subheadline.weight(.bold))
                            .shadow(color: Color.pvpVictory.opacity(0.25), radius: 4, y: 1)

                        Text("(\(Int(stat.winRate))%)")
                            .font(.caption)
                            .foregroundColor(Color.white.opacity(0.45))
                    }
                    .padding(12)
                    .background(
                        RoundedRectangle(cornerRadius: PvPTheme.cardRadiusSmall, style: .continuous)
                            .fill(PvPTheme.Gradients.cardElevated)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: PvPTheme.cardRadiusSmall, style: .continuous)
                            .strokeBorder(Color.pvpInterface.opacity(0.22), lineWidth: 1)
                    )
                    .shadow(color: Color.black.opacity(0.3), radius: 6, y: 3)
                }
            }
        }
        .padding(18)
        .background(
            RoundedRectangle(cornerRadius: PvPTheme.cardRadius, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [Color.pvpEpic.opacity(0.42), Color.pvpBackground.opacity(0.88)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        )
        .overlay(
            RoundedRectangle(cornerRadius: PvPTheme.cardRadius, style: .continuous)
                .strokeBorder(
                    LinearGradient(
                        colors: [.pvpInterface.opacity(0.4), .pvpVictory.opacity(0.2)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
        )
        .pvpCardShadow(PvPTheme.Shadow.card)
    }

    @ViewBuilder
    private func ratingHistoryChart(player: Player) -> some View {
        let history = viewModel.ratingHistory(for: player.id)

        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("Rating history")
                    .font(.headline)
                    .foregroundColor(.white)
                    .shadow(color: .black.opacity(0.35), radius: 2, y: 1)
                Spacer()
                Image(systemName: "chart.xyaxis.line")
                    .foregroundStyle(PvPTheme.Gradients.titleShine)
                    .font(.title3)
            }

            if history.isEmpty {
                Text("No data yet.")
                    .font(.caption)
                    .foregroundColor(Color.white.opacity(0.45))
                    .frame(maxWidth: .infinity, minHeight: 150, alignment: .center)
            } else {
                Chart(history) { data in
                    AreaMark(
                        x: .value("Match", data.matchNumber),
                        y: .value("Rating", data.rating)
                    )
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Color.pvpVictory.opacity(0.42), Color.pvpVictory.opacity(0.05)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .interpolationMethod(.monotone)

                    LineMark(
                        x: .value("Match", data.matchNumber),
                        y: .value("Rating", data.rating)
                    )
                    .foregroundStyle(Color.pvpVictory)
                    .lineStyle(StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round))
                    .interpolationMethod(.monotone)
                }
                .chartXAxis {
                    AxisMarks(values: .automatic) { _ in
                        AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5))
                            .foregroundStyle(Color.white.opacity(0.12))
                        AxisValueLabel()
                            .foregroundStyle(Color.white.opacity(0.45))
                    }
                }
                .chartYAxis {
                    AxisMarks(position: .leading, values: .automatic) { _ in
                        AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5))
                            .foregroundStyle(Color.white.opacity(0.12))
                        AxisValueLabel()
                            .foregroundStyle(Color.white.opacity(0.45))
                    }
                }
                .frame(height: 168)
            }
        }
        .padding(18)
        .background(
            RoundedRectangle(cornerRadius: PvPTheme.cardRadius, style: .continuous)
                .fill(PvPTheme.Gradients.cardElevated)
        )
        .overlay(
            RoundedRectangle(cornerRadius: PvPTheme.cardRadius, style: .continuous)
                .strokeBorder(
                    LinearGradient(
                        colors: [.pvpVictory.opacity(0.45), .pvpInterface.opacity(0.25)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
        )
        .pvpCardShadow(PvPTheme.Shadow.card)
    }
}
