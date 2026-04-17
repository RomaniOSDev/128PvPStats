//
//  PvPStatsViewModel.swift
//  128PvPStats
//

import Combine
import Foundation

@MainActor
final class PvPStatsViewModel: ObservableObject {
    @Published var players: [Player] = []
    @Published var matches: [Match] = []
    @Published var seasons: [Season] = []
    @Published var achievements: [Achievement] = []

    @Published var selectedPlayer: Player?

    struct RatingPoint: Identifiable {
        let matchNumber: Int
        let rating: Int

        var id: Int { matchNumber }
    }

    func ratingHistory(for playerId: UUID) -> [RatingPoint] {
        let playerMatches = matches.filter { $0.playerId == playerId }
            .sorted { $0.date < $1.date }

        return playerMatches.enumerated().map { index, match in
            RatingPoint(matchNumber: index + 1, rating: match.newRating)
        }
    }

    func recentMatches(for playerId: UUID) -> [Match] {
        Array(matches.filter { $0.playerId == playerId }
            .sorted { $0.date > $1.date }
            .prefix(10))
    }

    struct GameModeStat: Identifiable {
        let mode: GameMode
        let name: String
        let icon: String
        let wins: Int
        let losses: Int

        var id: String { mode.rawValue }

        var winRate: Double {
            let total = wins + losses
            guard total > 0 else { return 0 }
            return Double(wins) / Double(total) * 100
        }
    }

    var gameModeStats: [GameModeStat] {
        guard let player = selectedPlayer else { return [] }

        let playerMatches = matches.filter { $0.playerId == player.id }
        let grouped = Dictionary(grouping: playerMatches, by: { $0.gameMode })

        return grouped.map { mode, modeMatches in
            let wins = modeMatches.filter { $0.result == .victory }.count
            let losses = modeMatches.filter { $0.result == .defeat }.count
            return GameModeStat(
                mode: mode,
                name: mode.rawValue,
                icon: mode.icon,
                wins: wins,
                losses: losses
            )
        }
        .sorted { $0.winRate > $1.winRate }
    }

    func addPlayer(_ player: Player) {
        players.append(player)
        saveToUserDefaults()
    }

    func updatePlayer(_ player: Player) {
        if let index = players.firstIndex(where: { $0.id == player.id }) {
            players[index] = player
            saveToUserDefaults()
        }
    }

    func deletePlayer(_ player: Player) {
        players.removeAll { $0.id == player.id }
        matches.removeAll { $0.playerId == player.id }
        if selectedPlayer?.id == player.id {
            selectedPlayer = players.first
        }
        saveToUserDefaults()
    }

    func addMatch(_ match: Match) {
        matches.append(match)
        syncPlayerAggregateStats(for: match.playerId)
        checkAchievements(for: match.playerId)
        saveToUserDefaults()
    }

    func updateMatch(_ match: Match) {
        guard let index = matches.firstIndex(where: { $0.id == match.id }) else { return }
        matches[index] = match
        syncPlayerAggregateStats(for: match.playerId)
        checkAchievements(for: match.playerId)
        saveToUserDefaults()
    }

    func deleteMatch(_ match: Match) {
        let pid = match.playerId
        matches.removeAll { $0.id == match.id }
        syncPlayerAggregateStats(for: pid)
        checkAchievements(for: pid)
        saveToUserDefaults()
    }

    func toggleFavoriteMatch(_ match: Match) {
        if let index = matches.firstIndex(where: { $0.id == match.id }) {
            matches[index].isFavorite.toggle()
            saveToUserDefaults()
        }
    }

    private func syncPlayerAggregateStats(for playerId: UUID) {
        guard let index = players.firstIndex(where: { $0.id == playerId }) else { return }
        let playerMatches = matches.filter { $0.playerId == playerId }
        let chron = playerMatches.sorted { $0.date < $1.date }

        players[index].wins = playerMatches.filter { $0.result == .victory }.count
        players[index].losses = playerMatches.filter { $0.result == .defeat }.count
        players[index].kills = playerMatches.reduce(0) { $0 + $1.myStats.kills }
        players[index].deaths = playerMatches.reduce(0) { $0 + $1.myStats.deaths }
        players[index].assists = playerMatches.reduce(0) { $0 + $1.myStats.assists }

        if let last = chron.last {
            players[index].rating = last.newRating
        }

        let peakFromMatches = playerMatches.map(\.newRating).max() ?? 0
        if peakFromMatches > 0 {
            players[index].peakRating = peakFromMatches
        } else if playerMatches.isEmpty {
            players[index].peakRating = max(players[index].peakRating, players[index].rating)
        }
    }

    private func checkAchievements(for playerId: UUID, persist: Bool = true) {
        guard let player = players.first(where: { $0.id == playerId }) else { return }

        for i in achievements.indices where !achievements[i].isAchieved {
            var achieved = false

            switch achievements[i].name {
            case "First victory":
                achieved = player.wins >= 1
            case "10 wins":
                achieved = player.wins >= 10
            case "100 wins":
                achieved = player.wins >= 100
            case "1000 kills":
                achieved = player.kills >= 1000
            case "Rating 2000":
                achieved = player.rating >= 2000
            case "Rating 2500":
                achieved = player.rating >= 2500
            default:
                break
            }

            if achieved {
                achievements[i].isAchieved = true
                achievements[i].achievedAt = Date()
            }
        }
        if persist {
            saveToUserDefaults()
        }
    }

    private let playersKey = "pvpstats_players"
    private let matchesKey = "pvpstats_matches"
    private let seasonsKey = "pvpstats_seasons"
    private let achievementsKey = "pvpstats_achievements"

    func saveToUserDefaults() {
        if let encoded = try? JSONEncoder().encode(players) {
            UserDefaults.standard.set(encoded, forKey: playersKey)
        }
        if let encoded = try? JSONEncoder().encode(matches) {
            UserDefaults.standard.set(encoded, forKey: matchesKey)
        }
        if let encoded = try? JSONEncoder().encode(seasons) {
            UserDefaults.standard.set(encoded, forKey: seasonsKey)
        }
        if let encoded = try? JSONEncoder().encode(achievements) {
            UserDefaults.standard.set(encoded, forKey: achievementsKey)
        }
    }

    func loadFromUserDefaults() {
        if let data = UserDefaults.standard.data(forKey: playersKey),
           let decoded = try? JSONDecoder().decode([Player].self, from: data) {
            players = decoded
        }

        if let data = UserDefaults.standard.data(forKey: matchesKey),
           let decoded = try? JSONDecoder().decode([Match].self, from: data) {
            matches = decoded
        }

        if let data = UserDefaults.standard.data(forKey: seasonsKey),
           let decoded = try? JSONDecoder().decode([Season].self, from: data) {
            seasons = decoded
        }

        if let data = UserDefaults.standard.data(forKey: achievementsKey),
           let decoded = try? JSONDecoder().decode([Achievement].self, from: data) {
            achievements = decoded
        }

        if achievements.isEmpty {
            achievements = Self.defaultAchievements()
        }

        if players.isEmpty {
            loadDemoData()
        }

        if selectedPlayer == nil || players.first(where: { $0.id == selectedPlayer?.id }) == nil {
            selectedPlayer = players.first
        }

        for p in players {
            syncPlayerAggregateStats(for: p.id)
        }

        for p in players {
            checkAchievements(for: p.id, persist: false)
        }
        saveToUserDefaults()
    }

    private static func defaultAchievements() -> [Achievement] {
        [
            Achievement(id: UUID(), name: "First victory", description: "Earn your first win", icon: "crown.fill", requiredValue: 1, achievedAt: nil, isAchieved: false),
            Achievement(id: UUID(), name: "10 wins", description: "Earn 10 wins", icon: "star.fill", requiredValue: 10, achievedAt: nil, isAchieved: false),
            Achievement(id: UUID(), name: "100 wins", description: "Earn 100 wins", icon: "trophy.fill", requiredValue: 100, achievedAt: nil, isAchieved: false),
            Achievement(id: UUID(), name: "Rating 2000", description: "Reach 2000 rating", icon: "chart.line.uptrend.xyaxis", requiredValue: 2000, achievedAt: nil, isAchieved: false),
            Achievement(id: UUID(), name: "Rating 2500", description: "Reach 2500 rating", icon: "star.circle.fill", requiredValue: 2500, achievedAt: nil, isAchieved: false),
            Achievement(id: UUID(), name: "1000 kills", description: "Record 1000 kills", icon: "bolt.fill", requiredValue: 1000, achievedAt: nil, isAchieved: false)
        ]
    }

    private func loadDemoData() {
        let player = Player(
            id: UUID(),
            name: "Arthas",
            classType: .deathKnight,
            level: 80,
            specialization: "Unholy",
            guild: "North Dragons",
            rating: 2100,
            peakRating: 2150,
            wins: 45,
            losses: 30,
            kills: 320,
            deaths: 180,
            assists: 250,
            isFavorite: true,
            createdAt: Date()
        )

        players = [player]

        let match = Match(
            id: UUID(),
            date: Date().addingTimeInterval(-86400),
            gameMode: .arena,
            result: .victory,
            playerId: player.id,
            playerName: player.name,
            opponentName: "ShadowBlade",
            opponentClass: .rogue,
            teamMembers: [],
            opponents: [],
            myStats: PlayerStats(
                id: UUID(),
                kills: 3,
                deaths: 0,
                assists: 1,
                damage: 45000,
                healing: 5000,
                interrupts: 4,
                crowdControl: 2
            ),
            duration: 180,
            ratingChange: 15,
            newRating: 2115,
            notes: "Solid game.",
            isFavorite: true,
            createdAt: Date()
        )

        matches = [match]
        achievements = Self.defaultAchievements()

        for i in achievements.indices {
            switch achievements[i].name {
            case "First victory", "Rating 2000":
                achievements[i].isAchieved = true
                achievements[i].achievedAt = Date()
            default:
                break
            }
        }

        for p in players {
            syncPlayerAggregateStats(for: p.id)
        }
        checkAchievements(for: player.id)
        saveToUserDefaults()
    }
}
