//
//  MainTabView.swift
//  128PvPStats
//

import SwiftUI
import UIKit

struct MainTabView: View {
    @ObservedObject var viewModel: PvPStatsViewModel

    var body: some View {
        TabView {
            HomeView(viewModel: viewModel)
                .tabItem {
                    Label("Home", systemImage: "house.fill")
                }

            StatsView(viewModel: viewModel)
                .tabItem {
                    Label("Statistics", systemImage: "chart.bar.fill")
                }

            AchievementsView(viewModel: viewModel)
                .tabItem {
                    Label("Achievements", systemImage: "trophy.fill")
                }

            CompareView(viewModel: viewModel)
                .tabItem {
                    Label("Compare", systemImage: "arrow.left.and.right")
                }

            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gearshape.fill")
                }
        }
        .onAppear {
            viewModel.loadFromUserDefaults()
            let tab = UITabBarAppearance()
            tab.configureWithOpaqueBackground()
            tab.backgroundColor = UIColor(Color.pvpBackground)
            UITabBar.appearance().standardAppearance = tab
            UITabBar.appearance().scrollEdgeAppearance = tab
        }
        .tint(.pvpVictory)
    }
}
