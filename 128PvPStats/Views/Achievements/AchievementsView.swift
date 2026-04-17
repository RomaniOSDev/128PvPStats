//
//  AchievementsView.swift
//  128PvPStats
//

import SwiftUI

struct AchievementsView: View {
    @ObservedObject var viewModel: PvPStatsViewModel

    var body: some View {
        ZStack {
            PVPScreenBackdrop()

            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Achievements")
                            .font(.largeTitle)
                            .bold()
                            .foregroundStyle(PvPTheme.Gradients.titleShine)
                            .shadow(color: Color.black.opacity(0.45), radius: 6, y: 3)

                        Text("Unlock milestones as you climb the ladder.")
                            .font(.footnote)
                            .foregroundColor(Color.white.opacity(0.45))
                    }
                    .padding(.horizontal, 4)

                    LazyVGrid(columns: [GridItem(.flexible(), spacing: 14), GridItem(.flexible(), spacing: 14)], spacing: 14) {
                        ForEach(viewModel.achievements) { achievement in
                            AchievementCard(achievement: achievement)
                        }
                    }
                    .padding(.horizontal, 4)
                    .padding(.bottom, 28)
                }
                .padding(.top, 20)
            }
        }
    }
}
