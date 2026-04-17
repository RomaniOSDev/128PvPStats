//
//  PVPExternalURL.swift
//  128PvPStats
//

import Foundation

enum PVPExternalURL: String, CaseIterable {
    case privacyPolicy = "https://www.termsfeed.com/live/475ab8f1-09ae-45de-b6d2-ee3f24272918"
    case termsOfUse = "https://www.termsfeed.com/live/2221e0cc-dfad-417f-a41c-6acdbd7176e3"
}

extension PVPExternalURL {
    var url: URL? {
        URL(string: rawValue)
    }
}
