//
//  Season.swift
//  128PvPStats
//

import Foundation

struct Season: Identifiable, Codable {
    let id: UUID
    var name: String
    var startDate: Date
    var endDate: Date
    var matches: [UUID]
    var isActive: Bool
}
