//
//  HomeView.swift
//  128PvPStats
//

import Charts
import SwiftUI

struct HomeView: View {
    @ObservedObject var viewModel: PvPStatsViewModel

    @State private var showNewPlayerSheet = false
    @State private var showAddMatchSheet = false

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottomTrailing) {
                PVPScreenBackdrop()

                List {
                    Section {
                        headerBlock
                            .listRowBackground(Color.clear)
                            .listRowSeparator(.hidden)
                            .listRowInsets(EdgeInsets(top: 4, leading: 16, bottom: 12, trailing: 16))
                    }

                    if let player = viewModel.selectedPlayer {
                        Section {
                            playerHeroCard(player: player)
                                .listRowBackground(Color.clear)
                                .listRowSeparator(.hidden)
                                .listRowInsets(EdgeInsets(top: 0, leading: 16, bottom: 8, trailing: 16))

                            quickActionsRow(player: player)
                                .listRowBackground(Color.clear)
                                .listRowSeparator(.hidden)
                                .listRowInsets(EdgeInsets(top: 0, leading: 16, bottom: 12, trailing: 16))
                        }

                        Section {
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 12) {
                                    StatCard(
                                        title: "Rating",
                                        value: "\(player.rating)",
                                        icon: "star.fill",
                                        color: .pvpVictory,
                                        cardColor: Color.pvpEpic.opacity(0.35)
                                    )
                                    .shadow(color: Color.pvpVictory.opacity(0.15), radius: 8, y: 4)

                                    StatCard(
                                        title: "Wins",
                                        value: "\(player.wins)",
                                        icon: "crown.fill",
                                        color: .pvpVictory,
                                        cardColor: Color.pvpEpic.opacity(0.35)
                                    )

                                    StatCard(
                                        title: "Win rate",
                                        value: String(format: "%.1f%%", player.winRate),
                                        icon: "chart.line.uptrend.xyaxis",
                                        color: .pvpVictory,
                                        cardColor: Color.pvpEpic.opacity(0.35)
                                    )

                                    StatCard(
                                        title: "K/D",
                                        value: String(format: "%.2f", player.kdRatio),
                                        icon: "bolt.fill",
                                        color: .pvpInterface,
                                        cardColor: Color.pvpEpic.opacity(0.35)
                                    )
                                }
                                .padding(.vertical, 4)
                            }
                            .listRowBackground(Color.clear)
                            .listRowSeparator(.hidden)
                            .listRowInsets(EdgeInsets(top: 0, leading: 16, bottom: 8, trailing: 16))
                        }

                        Section {
                            ratingChartCard(player: player)
                                .listRowBackground(Color.clear)
                                .listRowSeparator(.hidden)
                                .listRowInsets(EdgeInsets(top: 0, leading: 16, bottom: 8, trailing: 16))
                        }

                        Section {
                            recentMatchesHeader(count: viewModel.recentMatches(for: player.id).count)
                                .listRowBackground(Color.clear)
                                .listRowSeparator(.hidden)
                                .listRowInsets(EdgeInsets(top: 4, leading: 16, bottom: 8, trailing: 16))
                        }

                        Section {
                            let matches = viewModel.recentMatches(for: player.id)
                            if matches.isEmpty {
                                Text("No matches logged yet. Tap Log match to add your first result.")
                                    .font(.subheadline)
                                    .foregroundColor(.gray)
                                    .padding(.vertical, 8)
                                    .listRowBackground(Color.clear)
                                    .listRowSeparator(.hidden)
                            } else {
                                ForEach(matches) { match in
                                    NavigationLink(value: match) {
                                        MatchCard(match: match)
                                    }
                                    .listRowBackground(Color.clear)
                                    .listRowSeparator(.hidden)
                                    .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
                                    .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                        Button(role: .destructive) {
                                            viewModel.deleteMatch(match)
                                        } label: {
                                            Label("Delete", systemImage: "trash")
                                        }
                                        Button {
                                            viewModel.toggleFavoriteMatch(match)
                                        } label: {
                                            Label("Favorite", systemImage: "star")
                                        }
                                        .tint(.pvpVictory)
                                    }
                                }
                            }
                        }
                    } else {
                        Section {
                            emptyState
                                .listRowBackground(Color.clear)
                                .listRowSeparator(.hidden)
                                .listRowInsets(EdgeInsets(top: 16, leading: 16, bottom: 24, trailing: 16))
                        }
                    }
                }
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
                .refreshable {
                    viewModel.loadFromUserDefaults()
                }

                addMatchFloatingButton
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("Home")
                        .font(.headline.weight(.bold))
                        .foregroundStyle(PvPTheme.Gradients.titleShine)
                        .shadow(color: Color.black.opacity(0.4), radius: 3, y: 2)
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Menu {
                        Button {
                            showNewPlayerSheet = true
                        } label: {
                            Label("New player", systemImage: "person.badge.plus")
                        }
                        if viewModel.selectedPlayer != nil {
                            Button {
                                showAddMatchSheet = true
                            } label: {
                                Label("Log match", systemImage: "plus.circle")
                            }
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                            .font(.title3)
                            .foregroundColor(.pvpInterface)
                    }
                }
            }
            .toolbarBackground(
                LinearGradient(
                    colors: [Color.pvpBackground.opacity(0.98), Color.pvpEpic.opacity(0.4)],
                    startPoint: .top,
                    endPoint: .bottom
                ),
                for: .navigationBar
            )
            .toolbarBackground(.visible, for: .navigationBar)
            .sheet(isPresented: $showNewPlayerSheet) {
                NewPlayerView(viewModel: viewModel)
            }
            .sheet(isPresented: $showAddMatchSheet) {
                if let player = viewModel.selectedPlayer {
                    AddMatchView(viewModel: viewModel, player: player, existingMatch: nil)
                }
            }
            .navigationDestination(for: Match.self) { match in
                MatchDetailView(viewModel: viewModel, matchId: match.id)
                    .navigationTitle("Match")
                    .navigationBarTitleDisplayMode(.inline)
            }
        }
    }

    private var headerBlock: some View {
        VStack(alignment: .leading, spacing: 12) {
            playerSwitcherMenu
            Text("Track rating, matches, and recent battles for your roster.")
                .font(.footnote)
                .foregroundColor(Color.white.opacity(0.55))
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var playerSwitcherMenu: some View {
        Menu {
            ForEach(viewModel.players) { player in
                Button {
                    viewModel.selectedPlayer = player
                } label: {
                    HStack {
                        Text(player.name)
                        if viewModel.selectedPlayer?.id == player.id {
                            Image(systemName: "checkmark")
                        }
                    }
                }
            }
            Divider()
            Button {
                showNewPlayerSheet = true
            } label: {
                Label("New player", systemImage: "person.badge.plus")
            }
        } label: {
            HStack(spacing: 14) {
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [Color.pvpInterface.opacity(0.5), Color.pvpEpic.opacity(0.7)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 44, height: 44)
                        .shadow(color: Color.pvpInterface.opacity(0.35), radius: 8, y: 3)
                    Image(systemName: "person.fill")
                        .font(.title3)
                        .foregroundColor(.white)
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text("Active player")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.55))
                    Text(viewModel.selectedPlayer?.name ?? "Choose player")
                        .font(.title3.weight(.semibold))
                        .foregroundColor(.white)
                }

                Spacer(minLength: 0)

                Image(systemName: "chevron.up.chevron.down")
                    .font(.caption.weight(.semibold))
                    .foregroundColor(.pvpInterface)
            }
            .padding(14)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(Color.pvpEpic.opacity(0.22))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .strokeBorder(Color.pvpInterface.opacity(0.35), lineWidth: 1)
            )
            .pvpCardShadow(PvPTheme.Shadow.soft)
        }
    }

    @ViewBuilder
    private func playerHeroCard(player: Player) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top, spacing: 16) {
                ZStack {
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [Color.pvpEpic.opacity(0.9), Color.pvpBackground],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 64, height: 64)
                        .overlay(
                            RoundedRectangle(cornerRadius: 18, style: .continuous)
                                .strokeBorder(Color.pvpVictory.opacity(0.45), lineWidth: 1)
                        )
                    Image(systemName: player.classType.icon)
                        .font(.system(size: 28))
                        .foregroundColor(.pvpVictory)
                }

                VStack(alignment: .leading, spacing: 6) {
                    Text(player.name)
                        .font(.title2.weight(.bold))
                        .foregroundColor(.white)
                    Text("Level \(player.level) · \(player.classType.rawValue)")
                        .font(.subheadline)
                        .foregroundColor(.white.opacity(0.65))
                    if let guild = player.guild, !guild.isEmpty {
                        Label(guild, systemImage: "building.columns.fill")
                            .font(.caption)
                            .foregroundColor(.pvpInterface)
                    }
                }
                Spacer(minLength: 0)
            }

            HStack(spacing: 10) {
                pillMetric(title: "Matches", value: "\(player.totalMatches)", accent: .pvpInterface)
                pillMetric(title: "Peak rating", value: "\(player.peakRating)", accent: .pvpVictory)
            }
        }
        .padding(18)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(Color.pvpEpic.opacity(0.18))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .strokeBorder(
                    LinearGradient(
                        colors: [Color.pvpInterface.opacity(0.5), Color.pvpVictory.opacity(0.25)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
        )
        .pvpCardShadow(PvPTheme.Shadow.card)
    }

    private func pillMetric(title: String, value: String, accent: Color) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title.uppercased())
                .font(.caption2.weight(.semibold))
                .foregroundColor(.white.opacity(0.45))
            Text(value)
                .font(.headline.monospacedDigit())
                .foregroundColor(accent)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(Color.pvpBackground.opacity(0.45))
        )
        .shadow(color: Color.black.opacity(0.3), radius: 6, y: 3)
    }

    @ViewBuilder
    private func quickActionsRow(player: Player) -> some View {
        HStack(spacing: 12) {
            Button {
                showAddMatchSheet = true
            } label: {
                Label("Log match", systemImage: "plus.circle.fill")
                    .font(.subheadline.weight(.semibold))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(
                        LinearGradient(
                            colors: [Color.pvpVictory, Color.pvpVictory.opacity(0.75)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .foregroundColor(.pvpBackground)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .shadow(color: Color.pvpVictory.opacity(0.45), radius: 12, y: 5)
            }
            .buttonStyle(.plain)

            Button {
                showNewPlayerSheet = true
            } label: {
                Label("Roster", systemImage: "person.2.fill")
                    .font(.subheadline.weight(.semibold))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(
                        LinearGradient(
                            colors: [Color.pvpEpic.opacity(0.55), Color.pvpBackground.opacity(0.75)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .foregroundColor(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .strokeBorder(Color.pvpInterface.opacity(0.45), lineWidth: 1)
                    )
                    .shadow(color: Color.black.opacity(0.35), radius: 10, y: 4)
            }
            .buttonStyle(.plain)
        }
    }

    private func recentMatchesHeader(count: Int) -> some View {
        HStack {
            HStack(spacing: 8) {
                Capsule()
                    .fill(PvPTheme.Gradients.victoryButton)
                    .frame(width: 4, height: 18)
                    .shadow(color: Color.pvpVictory.opacity(0.4), radius: 6, y: 2)
                Text("Recent matches")
                    .font(.headline)
                    .foregroundColor(.white)
            }
            Spacer()
            Text("\(count)")
                .font(.caption.weight(.bold))
                .foregroundColor(.pvpBackground)
                .padding(.horizontal, 10)
                .padding(.vertical, 4)
                .background(
                    Capsule()
                        .fill(PvPTheme.Gradients.victoryButton)
                        .shadow(color: Color.pvpVictory.opacity(0.35), radius: 6, y: 2)
                )
        }
    }

    private var emptyState: some View {
        VStack(spacing: 20) {
            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [Color.pvpEpic.opacity(0.65), Color.pvpBackground.opacity(0.3)],
                            center: .center,
                            startRadius: 0,
                            endRadius: 56
                        )
                    )
                    .frame(width: 96, height: 96)
                    .shadow(color: Color.pvpInterface.opacity(0.25), radius: 16, y: 6)
                Image(systemName: "person.3.sequence.fill")
                    .font(.system(size: 40))
                    .foregroundStyle(Color.pvpInterface, Color.pvpVictory.opacity(0.85))
            }

            VStack(spacing: 8) {
                Text("Build your roster")
                    .font(.title2.weight(.bold))
                    .foregroundColor(.white)
                Text("Create a player profile to log matches, rating changes, and combat stats.")
                    .font(.subheadline)
                    .foregroundColor(.gray)
                    .multilineTextAlignment(.center)
            }

            Button {
                showNewPlayerSheet = true
            } label: {
                Text("Create player")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(PvPTheme.Gradients.victoryButton)
                    .foregroundColor(.pvpBackground)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .shadow(color: Color.pvpVictory.opacity(0.45), radius: 14, y: 6)
            }
            .buttonStyle(.plain)
        }
        .frame(maxWidth: .infinity)
    }

    private var addMatchFloatingButton: some View {
        Button {
            guard viewModel.selectedPlayer != nil else { return }
            showAddMatchSheet = true
        } label: {
            ZStack {
                Circle()
                    .fill(PvPTheme.Gradients.victoryButton)
                    .frame(width: 60, height: 60)
                    .shadow(color: Color.black.opacity(0.45), radius: 10, y: 6)
                    .shadow(color: Color.pvpVictory.opacity(0.55), radius: 16, y: 4)
                Circle()
                    .strokeBorder(Color.white.opacity(0.28), lineWidth: 1)
                    .frame(width: 60, height: 60)
                Image(systemName: "plus")
                    .font(.title2.weight(.bold))
                    .foregroundColor(.pvpBackground)
            }
        }
        .padding(22)
        .disabled(viewModel.selectedPlayer == nil)
        .opacity(viewModel.selectedPlayer == nil ? 0.35 : 1)
        .accessibilityLabel("Log match")
    }

    @ViewBuilder
    private func ratingChartCard(player: Player) -> some View {
        let history = viewModel.ratingHistory(for: player.id)

        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Rating progression")
                    .font(.headline)
                    .foregroundColor(.white)
                    .shadow(color: .black.opacity(0.35), radius: 2, y: 1)
                Spacer()
                Image(systemName: "chart.xyaxis.line")
                    .foregroundStyle(PvPTheme.Gradients.titleShine)
            }

            if history.isEmpty {
                Text("Play and log matches to see your rating curve.")
                    .font(.caption)
                    .foregroundColor(Color.white.opacity(0.45))
                    .frame(maxWidth: .infinity, minHeight: 140, alignment: .center)
            } else {
                Chart(history) { data in
                    AreaMark(
                        x: .value("Match", data.matchNumber),
                        y: .value("Rating", data.rating)
                    )
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Color.pvpVictory.opacity(0.45), Color.pvpVictory.opacity(0.05)],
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

                    PointMark(
                        x: .value("Match", data.matchNumber),
                        y: .value("Rating", data.rating)
                    )
                    .foregroundStyle(Color.pvpVictory)
                    .symbolSize(36)
                }
                .chartXAxis {
                    AxisMarks(values: .automatic) { _ in
                        AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5))
                            .foregroundStyle(Color.white.opacity(0.12))
                        AxisTick(stroke: StrokeStyle(lineWidth: 0.5))
                            .foregroundStyle(Color.white.opacity(0.25))
                        AxisValueLabel()
                            .foregroundStyle(Color.gray)
                    }
                }
                .chartYAxis {
                    AxisMarks(position: .leading, values: .automatic) { _ in
                        AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5))
                            .foregroundStyle(Color.white.opacity(0.12))
                        AxisValueLabel()
                            .foregroundStyle(Color.gray)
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
                        colors: [.pvpVictory.opacity(0.4), .pvpInterface.opacity(0.28)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
        )
        .pvpCardShadow(PvPTheme.Shadow.card)
    }
}

#Preview {
    HomeView(viewModel: PvPStatsViewModel())
}
