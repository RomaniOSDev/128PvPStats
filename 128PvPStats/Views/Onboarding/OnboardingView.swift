//
//  OnboardingView.swift
//  128PvPStats
//

import SwiftUI
import UIKit

private enum OnboardingLayout {
    static let contentHorizontal: CGFloat = 28
    static let contentTop: CGFloat = 20
    static let contentBottom: CGFloat = 24
    static let barHorizontal: CGFloat = 24
    static let barTopSkip: EdgeInsets = .init(top: 10, leading: barHorizontal, bottom: 8, trailing: barHorizontal)
    static let barBottom: EdgeInsets = .init(top: 16, leading: barHorizontal, bottom: 12, trailing: barHorizontal)
}

struct OnboardingView: View {
    var onComplete: () -> Void

    @State private var page = 0

    private let pages: [OnboardingPageModel] = [
        OnboardingPageModel(
            symbol: "list.bullet.rectangle.portrait.fill",
            symbolColors: [Color.pvpInterface, Color.pvpEpic],
            title: "Log every fight",
            text: "Record matches, K/D/A, damage, and rating changes. Everything stays on your device."
        ),
        OnboardingPageModel(
            symbol: "chart.xyaxis.line",
            symbolColors: [Color.pvpVictory, Color.pvpInterface],
            title: "See your climb",
            text: "Follow rating over time and break down performance by game mode on the stats tab."
        ),
        OnboardingPageModel(
            symbol: "trophy.fill",
            symbolColors: [Color.pvpVictory, Color.pvpEpic],
            title: "Hit your milestones",
            text: "Unlock achievements and compare players side by side to see who edges ahead."
        )
    ]

    var body: some View {
        ZStack {
            PVPScreenBackdrop()

            TabView(selection: $page) {
                ForEach(Array(pages.enumerated()), id: \.offset) { index, model in
                    OnboardingPageContent(model: model)
                        .tag(index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .always))
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .ignoresSafeArea(edges: .horizontal)
            .safeAreaInset(edge: .top, spacing: 0) {
                HStack {
                    Spacer(minLength: 0)
                    Button("Skip") {
                        finish()
                    }
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(.pvpInterface)
                }
                .padding(OnboardingLayout.barTopSkip)
                .frame(maxWidth: .infinity)
                .background(Color.clear)
            }
            .safeAreaInset(edge: .bottom, spacing: 0) {
                VStack(spacing: 12) {
                    Button {
                        if page < pages.count - 1 {
                            withAnimation(.easeInOut) {
                                page += 1
                            }
                        } else {
                            finish()
                        }
                    } label: {
                        Text(page < pages.count - 1 ? "Next" : "Get started")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(PvPTheme.Gradients.victoryButton)
                            .foregroundColor(.pvpBackground)
                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                            .shadow(color: Color.pvpVictory.opacity(0.45), radius: 14, y: 6)
                    }
                    .buttonStyle(.plain)

                    if page > 0 {
                        Button {
                            withAnimation(.easeInOut) {
                                page -= 1
                            }
                        } label: {
                            Text("Back")
                                .font(.subheadline.weight(.medium))
                                .foregroundColor(.pvpInterface)
                        }
                    }
                }
                .padding(OnboardingLayout.barBottom)
                .frame(maxWidth: .infinity)
                .background(Color.clear)
            }
        }
        .ignoresSafeArea()
        .onAppear {
            let appearance = UIPageControl.appearance()
            appearance.currentPageIndicatorTintColor = UIColor(Color.pvpVictory)
            appearance.pageIndicatorTintColor = UIColor(Color.white.opacity(0.25))
        }
    }

    private func finish() {
        onComplete()
    }
}

private struct OnboardingPageModel {
    let symbol: String
    let symbolColors: [Color]
    let title: String
    let text: String
}

private struct OnboardingPageContent: View {
    let model: OnboardingPageModel

    var body: some View {
        pageContentStack
            .padding(.horizontal, OnboardingLayout.contentHorizontal)
            .padding(.top, OnboardingLayout.contentTop)
            .padding(.bottom, OnboardingLayout.contentBottom)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var pageContentStack: some View {
        VStack(spacing: 28) {
            Spacer(minLength: 0)

            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                model.symbolColors[0].opacity(0.5),
                                Color.clear
                            ],
                            center: .center,
                            startRadius: 0,
                            endRadius: 100
                        )
                    )
                    .frame(width: 200, height: 200)
                    .shadow(color: model.symbolColors[0].opacity(0.35), radius: 24, y: 8)

                Image(systemName: model.symbol)
                    .font(.system(size: 72, weight: .medium))
                    .symbolRenderingMode(.palette)
                    .foregroundStyle(
                        model.symbolColors[0],
                        model.symbolColors.count > 1 ? model.symbolColors[1] : Color.white.opacity(0.9)
                    )
                    .shadow(color: .black.opacity(0.35), radius: 8, y: 4)
            }

            VStack(spacing: 16) {
                Text(model.title)
                    .font(.title.bold())
                    .multilineTextAlignment(.center)
                    .foregroundStyle(PvPTheme.Gradients.titleShine)
                    .shadow(color: .black.opacity(0.4), radius: 4, y: 2)

                Text(model.text)
                    .font(.body)
                    .multilineTextAlignment(.center)
                    .foregroundColor(Color.white.opacity(0.65))
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer(minLength: 0)
        }
    }
}

#Preview {
    OnboardingView(onComplete: {})
}
