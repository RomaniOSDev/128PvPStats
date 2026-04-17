//
//  MatchDetailView.swift
//  128PvPStats
//

import SwiftUI

struct MatchDetailView: View {
    @ObservedObject var viewModel: PvPStatsViewModel
    let matchId: UUID

    @Environment(\.dismiss) private var dismiss

    @State private var showEditSheet = false
    @State private var showDeleteConfirmation = false

    private var match: Match? {
        viewModel.matches.first { $0.id == matchId }
    }

    var body: some View {
        ZStack {
            PVPScreenBackdrop()

            Group {
                if let match {
                    content(match: match)
                } else {
                    Text("Match not found")
                        .foregroundColor(.white)
                }
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showEditSheet) {
            if let match, let player = viewModel.players.first(where: { $0.id == match.playerId }) {
                AddMatchView(viewModel: viewModel, player: player, existingMatch: match)
            }
        }
        .alert("Delete match?", isPresented: $showDeleteConfirmation) {
            Button("Cancel", role: .cancel) {}
            Button("Delete", role: .destructive) {
                if let m = match {
                    viewModel.deleteMatch(m)
                    dismiss()
                }
            }
        } message: {
            Text("This cannot be undone.")
        }
    }

    @ViewBuilder
    private func content(match: Match) -> some View {
        ScrollView {
            VStack(spacing: 20) {
                header(match: match)
                myStatsSection(match: match)
                infoGrid(match: match)
                actions()
            }
            .padding(.horizontal, 4)
            .padding(.bottom, 28)
        }
    }

    @ViewBuilder
    private func header(match: Match) -> some View {
        VStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [Color.pvpInterface.opacity(0.55), Color.pvpEpic.opacity(0.25)],
                            center: .center,
                            startRadius: 0,
                            endRadius: 52
                        )
                    )
                    .frame(width: 96, height: 96)
                    .shadow(color: Color.pvpInterface.opacity(0.35), radius: 16, y: 6)

                Image(systemName: match.gameMode.icon)
                    .foregroundColor(.white)
                    .font(.system(size: 44, weight: .medium))
            }

            Text(match.gameMode.rawValue)
                .font(.title2.weight(.bold))
                .foregroundColor(.white)
                .shadow(color: .black.opacity(0.35), radius: 3, y: 2)

            Text(formattedDateTime(match.date))
                .font(.caption)
                .foregroundColor(Color.white.opacity(0.45))

            HStack(spacing: 8) {
                Image(systemName: match.result.icon)
                    .foregroundColor(match.result.color)
                Text(match.result.rawValue)
                    .font(.title3.weight(.bold))
                    .foregroundColor(match.result.color)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 10)
            .background(
                Capsule()
                    .fill(
                        LinearGradient(
                            colors: [
                                match.result.color.opacity(0.38),
                                match.result.color.opacity(0.12)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            )
            .overlay(
                Capsule()
                    .strokeBorder(match.result.color.opacity(0.55), lineWidth: 1)
            )
            .shadow(color: match.result.color.opacity(0.25), radius: 10, y: 4)

            if match.ratingChange != 0 {
                Text("Rating: \(match.ratingChange > 0 ? "+" : "")\(match.ratingChange)")
                    .font(.headline.weight(.semibold))
                    .foregroundColor(match.ratingChange > 0 ? .pvpVictory : .pvpInterface)
                    .shadow(
                        color: (match.ratingChange > 0 ? Color.pvpVictory : Color.pvpInterface).opacity(0.35),
                        radius: 6,
                        y: 2
                    )
            }
        }
        .padding(22)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: PvPTheme.cardRadius, style: .continuous)
                .fill(PvPTheme.Gradients.cardElevated)
        )
        .overlay(
            RoundedRectangle(cornerRadius: PvPTheme.cardRadius, style: .continuous)
                .strokeBorder(
                    LinearGradient(
                        colors: [.pvpInterface.opacity(0.5), .pvpVictory.opacity(0.28)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
        )
        .pvpCardShadow(PvPTheme.Shadow.card)
        .padding(.horizontal, 12)
        .padding(.top, 8)
    }

    @ViewBuilder
    private func myStatsSection(match: Match) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("My stats")
                .font(.headline)
                .foregroundColor(.white)
                .shadow(color: .black.opacity(0.35), radius: 2, y: 1)

            HStack(spacing: 8) {
                StatBadge(title: "Kills", value: "\(match.myStats.kills)", color: .pvpVictory)
                StatBadge(title: "Deaths", value: "\(match.myStats.deaths)", color: .pvpInterface)
                StatBadge(title: "Assists", value: "\(match.myStats.assists)", color: .pvpEpic)
                StatBadge(
                    title: "K/D",
                    value: String(format: "%.2f", Double(match.myStats.kills) / Double(max(match.myStats.deaths, 1))),
                    color: .pvpVictory
                )
            }

            HStack(spacing: 8) {
                StatBadge(title: "Damage", value: formatNumber(match.myStats.damage), color: .pvpVictory)
                StatBadge(title: "Healing", value: formatNumber(match.myStats.healing), color: .pvpInterface)
                StatBadge(title: "Interrupts", value: "\(match.myStats.interrupts)", color: .pvpEpic)
                StatBadge(title: "CC", value: "\(match.myStats.crowdControl)", color: .pvpVictory)
            }
        }
        .padding(18)
        .background(
            RoundedRectangle(cornerRadius: PvPTheme.cardRadius, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [Color.pvpEpic.opacity(0.45), Color.pvpBackground.opacity(0.9)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        )
        .overlay(
            RoundedRectangle(cornerRadius: PvPTheme.cardRadius, style: .continuous)
                .strokeBorder(Color.pvpInterface.opacity(0.28), lineWidth: 1)
        )
        .pvpCardShadow(PvPTheme.Shadow.card)
        .padding(.horizontal, 12)
    }

    @ViewBuilder
    private func infoGrid(match: Match) -> some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
            InfoBox(title: "Duration", value: "\(match.duration / 60) min", icon: "clock.fill", color: .pvpInterface)
            InfoBox(title: "Opponent", value: match.opponentName, icon: "flag.fill", color: .pvpVictory)
            if let opponentClass = match.opponentClass {
                InfoBox(title: "Opponent class", value: opponentClass.rawValue, icon: "person.fill", color: .pvpEpic)
            }
        }
        .padding(.horizontal, 12)

        if let notes = match.notes, !notes.isEmpty {
            VStack(alignment: .leading, spacing: 10) {
                Text("Notes")
                    .font(.headline)
                    .foregroundColor(.white)
                Text(notes)
                    .font(.body)
                    .foregroundColor(Color.white.opacity(0.55))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(18)
            .background(
                RoundedRectangle(cornerRadius: PvPTheme.cardRadius, style: .continuous)
                    .fill(PvPTheme.Gradients.cardElevated)
            )
            .overlay(
                RoundedRectangle(cornerRadius: PvPTheme.cardRadius, style: .continuous)
                    .strokeBorder(Color.pvpVictory.opacity(0.22), lineWidth: 1)
            )
            .pvpCardShadow(PvPTheme.Shadow.soft)
            .padding(.horizontal, 12)
        }
    }

    @ViewBuilder
    private func actions() -> some View {
        HStack(spacing: 14) {
            Button {
                showEditSheet = true
            } label: {
                Text("Edit")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(PvPTheme.Gradients.victoryButton)
                    .foregroundColor(.pvpBackground)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .shadow(color: Color.pvpVictory.opacity(0.45), radius: 12, y: 5)
            }
            .buttonStyle(.plain)

            Button {
                showDeleteConfirmation = true
            } label: {
                Text("Delete")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(Color.pvpEpic.opacity(0.35))
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .strokeBorder(
                                LinearGradient(
                                    colors: [.pvpVictory, .pvpVictory.opacity(0.4)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 1.5
                            )
                    )
                    .foregroundColor(.pvpVictory)
                    .shadow(color: Color.black.opacity(0.35), radius: 10, y: 4)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 12)
    }
}
