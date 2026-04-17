//
//  Formatting.swift
//  128PvPStats
//

import Foundation

private let pvpLocale = Locale(identifier: "en_US_POSIX")

func formattedDate(_ date: Date) -> String {
    let formatter = DateFormatter()
    formatter.dateFormat = "MMMM d, yyyy"
    formatter.locale = pvpLocale
    return formatter.string(from: date)
}

func formattedDateTime(_ date: Date) -> String {
    let formatter = DateFormatter()
    formatter.dateFormat = "MMM d, yyyy, HH:mm"
    formatter.locale = pvpLocale
    return formatter.string(from: date)
}

func formattedShortDate(_ date: Date) -> String {
    let formatter = DateFormatter()
    formatter.dateFormat = "MM/dd/yyyy"
    formatter.locale = pvpLocale
    return formatter.string(from: date)
}

func formatNumber(_ number: Int) -> String {
    if number >= 1_000_000 {
        return String(format: "%.1fM", Double(number) / 1_000_000)
    } else if number >= 1000 {
        return String(format: "%.1fK", Double(number) / 1000)
    }
    return "\(number)"
}
