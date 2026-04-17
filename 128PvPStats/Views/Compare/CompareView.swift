//
//  CompareView.swift
//  128PvPStats
//

import SwiftUI

struct CompareView: View {
    @ObservedObject var viewModel: PvPStatsViewModel

    @State private var leftPlayer: Player?
    @State private var rightPlayer: Player?

    var body: some View {
        ZStack {
            PVPScreenBackdrop()

            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    Text("Compare players")
                        .font(.largeTitle)
                        .bold()
                        .foregroundStyle(PvPTheme.Gradients.titleShine)
                        .shadow(color: Color.black.opacity(0.45), radius: 6, y: 3)
                        .padding(.horizontal, 4)

                    HStack(alignment: .center, spacing: 12) {
                        playerMenu(selection: $leftPlayer)
                        vsBadge
                        playerMenu(selection: $rightPlayer)
                    }
                    .padding(.horizontal, 4)

                    if let left = leftPlayer, let right = rightPlayer {
                        compareTable(left: left, right: right)
                    } else {
                        Text("Pick two players to compare.")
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
                .padding(.vertical, 18)
                .padding(.horizontal, 8)
            }
        }
        .onAppear {
            if leftPlayer == nil { leftPlayer = viewModel.players.first }
            if rightPlayer == nil { rightPlayer = viewModel.players.dropFirst().first }
        }
        .onChange(of: viewModel.players.map(\.id)) { _ in
            let players = viewModel.players
            if let l = leftPlayer, !players.contains(where: { $0.id == l.id }) {
                leftPlayer = players.first
            }
            if let r = rightPlayer, !players.contains(where: { $0.id == r.id }) {
                rightPlayer = players.dropFirst().first ?? players.first
            }
        }
    }

    private var vsBadge: some View {
        Text("VS")
            .font(.caption.weight(.black))
            .foregroundColor(.pvpBackground)
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .background(
                Capsule()
                    .fill(PvPTheme.Gradients.vsBadge)
                    .shadow(color: Color.pvpVictory.opacity(0.45), radius: 10, y: 4)
            )
            .overlay(
                Capsule()
                    .strokeBorder(Color.white.opacity(0.25), lineWidth: 1)
            )
    }

    private func playerMenu(selection: Binding<Player?>) -> some View {
        Menu {
            ForEach(viewModel.players) { player in
                Button(player.name) {
                    selection.wrappedValue = player
                }
            }
        } label: {
            Text(selection.wrappedValue?.name ?? "Choose player")
                .font(.subheadline.weight(.semibold))
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .frame(maxWidth: .infinity)
                .padding(14)
                .background(
                    RoundedRectangle(cornerRadius: PvPTheme.cardRadiusSmall, style: .continuous)
                        .fill(PvPTheme.Gradients.cardElevated)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: PvPTheme.cardRadiusSmall, style: .continuous)
                        .strokeBorder(
                            LinearGradient(
                                colors: [.pvpInterface.opacity(0.55), .pvpEpic.opacity(0.35)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1
                        )
                )
                .foregroundColor(.white)
                .shadow(color: Color.black.opacity(0.35), radius: 8, y: 4)
        }
    }

    @ViewBuilder
    private func compareTable(left: Player, right: Player) -> some View {
        VStack(spacing: 12) {
            CompareRow(
                title: "Rating",
                left: "\(left.rating)",
                right: "\(right.rating)",
                leftColor: left.rating > right.rating ? .pvpVictory : .pvpInterface,
                rightColor: right.rating > left.rating ? .pvpVictory : .pvpInterface
            )

            CompareRow(
                title: "Win rate",
                left: String(format: "%.1f%%", left.winRate),
                right: String(format: "%.1f%%", right.winRate),
                leftColor: left.winRate > right.winRate ? .pvpVictory : .pvpInterface,
                rightColor: right.winRate > left.winRate ? .pvpVictory : .pvpInterface
            )

            CompareRow(
                title: "K/D",
                left: String(format: "%.2f", left.kdRatio),
                right: String(format: "%.2f", right.kdRatio),
                leftColor: left.kdRatio > right.kdRatio ? .pvpVictory : .pvpInterface,
                rightColor: right.kdRatio > left.kdRatio ? .pvpVictory : .pvpInterface
            )

            CompareRow(
                title: "Total matches",
                left: "\(left.totalMatches)",
                right: "\(right.totalMatches)",
                leftColor: left.totalMatches > right.totalMatches ? .pvpVictory : .pvpInterface,
                rightColor: right.totalMatches > left.totalMatches ? .pvpVictory : .pvpInterface
            )
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: PvPTheme.cardRadius, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [Color.pvpEpic.opacity(0.4), Color.pvpBackground.opacity(0.92)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        )
        .overlay(
            RoundedRectangle(cornerRadius: PvPTheme.cardRadius, style: .continuous)
                .strokeBorder(
                    LinearGradient(
                        colors: [.pvpVictory.opacity(0.35), .pvpInterface.opacity(0.4)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
        )
        .pvpCardShadow(PvPTheme.Shadow.card)
        .padding(.horizontal, 4)
    }
}
