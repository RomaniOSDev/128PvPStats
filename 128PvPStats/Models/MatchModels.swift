//
//  MatchModels.swift
//  128PvPStats
//

import Foundation

struct TeamMember: Identifiable, Codable {
    let id: UUID
    var name: String
    var classType: ClassType
    var kills: Int
    var deaths: Int
    var assists: Int
    var damage: Int
    var healing: Int
}

struct PlayerStats: Identifiable, Codable {
    let id: UUID
    var kills: Int
    var deaths: Int
    var assists: Int
    var damage: Int
    var healing: Int
    var interrupts: Int
    var crowdControl: Int
}

struct Match: Identifiable, Codable, Hashable {
    let id: UUID
    let date: Date
    var gameMode: GameMode
    var result: MatchResult
    var playerId: UUID
    var playerName: String
    var opponentName: String
    var opponentClass: ClassType?
    var teamMembers: [TeamMember]
    var opponents: [TeamMember]
    var myStats: PlayerStats
    var duration: Int
    var ratingChange: Int
    var newRating: Int
    var notes: String?
    var isFavorite: Bool
    let createdAt: Date

    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }

    static func == (lhs: Match, rhs: Match) -> Bool {
        lhs.id == rhs.id
    }
}
