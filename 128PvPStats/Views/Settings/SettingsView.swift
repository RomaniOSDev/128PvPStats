//
//  SettingsView.swift
//  128PvPStats
//

import StoreKit
import SwiftUI
import UIKit

struct SettingsView: View {
    var body: some View {
        NavigationStack {
            ZStack {
                PVPScreenBackdrop()

                List {
                    Section {
                        Button {
                            rateApp()
                        } label: {
                            Label("Rate us", systemImage: "star.fill")
                                .foregroundColor(.white)
                        }
                        .listRowBackground(settingsRowBackground)

                        Button {
                            openURL(.privacyPolicy)
                        } label: {
                            Label("Privacy policy", systemImage: "hand.raised.fill")
                                .foregroundColor(.white)
                        }
                        .listRowBackground(settingsRowBackground)

                        Button {
                            openURL(.termsOfUse)
                        } label: {
                            Label("Terms of use", systemImage: "doc.text.fill")
                                .foregroundColor(.white)
                        }
                        .listRowBackground(settingsRowBackground)
                    } header: {
                        Text("Support & legal")
                            .foregroundColor(Color.white.opacity(0.45))
                    }
                }
                .scrollContentBackground(.hidden)
                .listSectionSeparatorTint(.pvpInterface.opacity(0.35))
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.large)
            .toolbarBackground(
                LinearGradient(
                    colors: [Color.pvpBackground.opacity(0.98), Color.pvpEpic.opacity(0.4)],
                    startPoint: .top,
                    endPoint: .bottom
                ),
                for: .navigationBar
            )
            .toolbarBackground(.visible, for: .navigationBar)
        }
    }

    private var settingsRowBackground: LinearGradient {
        LinearGradient(
            colors: [
                Color.pvpEpic.opacity(0.5),
                Color.pvpBackground.opacity(0.94)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    private func openURL(_ link: PVPExternalURL) {
        if let url = URL(string: link.rawValue) {
            UIApplication.shared.open(url)
        }
    }

    private func rateApp() {
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
            SKStoreReviewController.requestReview(in: windowScene)
        }
    }
}

#Preview {
    SettingsView()
}
