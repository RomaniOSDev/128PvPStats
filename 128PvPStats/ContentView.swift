//
//  ContentView.swift
//  128PvPStats
//

import SwiftUI

struct ContentView: View {
    @AppStorage("pvp_onboarding_completed") private var onboardingCompleted = false
    @StateObject private var viewModel = PvPStatsViewModel()

    var body: some View {
        Group {
            if onboardingCompleted {
                MainTabView(viewModel: viewModel)
            } else {
                OnboardingView {
                    onboardingCompleted = true
                }
            }
        }
    }
}

#Preview {
    ContentView()
}
