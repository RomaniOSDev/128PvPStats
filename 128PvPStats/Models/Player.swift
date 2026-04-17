//
//  Player.swift
//  128PvPStats
//

import Foundation

struct Player: Identifiable, Codable {
    let id: UUID
    var name: String
    var classType: ClassType
    var level: Int
    var specialization: String?
    var guild: String?
    var rating: Int
    var peakRating: Int
    var wins: Int
    var losses: Int
    var kills: Int
    var deaths: Int
    var assists: Int
    var isFavorite: Bool
    let createdAt: Date

    var totalMatches: Int {
        wins + losses
    }

    var winRate: Double {
        guard totalMatches > 0 else { return 0 }
        return Double(wins) / Double(totalMatches) * 100
    }

    var kdRatio: Double {
        guard deaths > 0 else { return Double(kills) }
        return Double(kills) / Double(deaths)
    }
}
