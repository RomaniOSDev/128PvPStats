//
//  Enums.swift
//  128PvPStats
//

import SwiftUI

enum GameMode: String, CaseIterable, Codable {
    case arena = "Arena 2v2"
    case arena3v3 = "Arena 3v3"
    case battleground = "Battleground"
    case duel = "Duel"
    case ratedBg = "Rated BG"
    case skirmish = "Skirmish"

    var icon: String {
        switch self {
        case .arena: return "person.2.fill"
        case .arena3v3: return "person.3.fill"
        case .battleground: return "flag.fill"
        case .duel: return "person.fill"
        case .ratedBg: return "star.fill"
        case .skirmish: return "bolt.fill"
        }
    }
}

enum ClassType: String, CaseIterable, Codable {
    case warrior = "Warrior"
    case paladin = "Paladin"
    case hunter = "Hunter"
    case rogue = "Rogue"
    case priest = "Priest"
    case mage = "Mage"
    case warlock = "Warlock"
    case druid = "Druid"
    case shaman = "Shaman"
    case deathKnight = "Death Knight"
    case demonHunter = "Demon Hunter"
    case monk = "Monk"

    var icon: String {
        switch self {
        case .warrior: return "shield.fill"
        case .paladin: return "cross.fill"
        case .hunter: return "arrow.right.circle.fill"
        case .rogue: return "eye.slash.fill"
        case .priest: return "wand.and.stars"
        case .mage: return "bolt.fill"
        case .warlock: return "flame.fill"
        case .druid: return "leaf.fill"
        case .shaman: return "tornado"
        case .deathKnight: return "moon.circle.fill"
        case .demonHunter: return "eye.fill"
        case .monk: return "figure.martial.arts"
        }
    }
}

enum MatchResult: String, CaseIterable, Codable {
    case victory = "Victory"
    case defeat = "Defeat"

    var color: Color {
        switch self {
        case .victory: return .pvpVictory
        case .defeat: return .pvpInterface.opacity(0.7)
        }
    }

    var icon: String {
        switch self {
        case .victory: return "crown.fill"
        case .defeat: return "xmark.circle.fill"
        }
    }
}
