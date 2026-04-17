//
//  NewPlayerView.swift
//  128PvPStats
//

import SwiftUI

struct NewPlayerView: View {
    @ObservedObject var viewModel: PvPStatsViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var classType: ClassType = .warrior
    @State private var level = 70
    @State private var specialization = ""
    @State private var guild = ""
    @State private var rating = 0

    private var formSectionBackground: LinearGradient {
        LinearGradient(
            colors: [
                Color.pvpEpic.opacity(0.5),
                Color.pvpBackground.opacity(0.94)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    var body: some View {
        NavigationStack {
            ZStack {
                PVPScreenBackdrop()

                Form {
                    Section {
                        TextField("Name", text: $name)
                            .foregroundColor(.white)
                            .accentColor(.pvpInterface)

                        Picker("Class", selection: $classType) {
                            ForEach(ClassType.allCases, id: \.self) { c in
                                Label(c.rawValue, systemImage: c.icon).tag(c)
                            }
                        }
                        .accentColor(.pvpInterface)

                        Stepper("Level: \(level)", value: $level, in: 1 ... 80)

                        TextField("Specialization (optional)", text: $specialization)
                            .foregroundColor(.white)
                            .accentColor(.pvpInterface)

                        TextField("Guild (optional)", text: $guild)
                            .foregroundColor(.white)
                            .accentColor(.pvpInterface)

                        Stepper("Starting rating: \(rating)", value: $rating, in: 0 ... 4000, step: 50)
                    }
                    .listRowBackground(formSectionBackground)
                }
                .scrollContentBackground(.hidden)
                .listSectionSeparatorTint(.pvpInterface.opacity(0.35))
            }
            .preferredColorScheme(.dark)
            .navigationTitle("New player")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(
                LinearGradient(
                    colors: [Color.pvpBackground, Color.pvpEpic.opacity(0.35)],
                    startPoint: .top,
                    endPoint: .bottom
                ),
                for: .navigationBar
            )
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .foregroundColor(.pvpVictory)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }
                        .foregroundColor(.pvpVictory)
                        .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
        .foregroundColor(.white)
    }

    private func save() {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        let spec = specialization.trimmingCharacters(in: .whitespacesAndNewlines)
        let g = guild.trimmingCharacters(in: .whitespacesAndNewlines)

        let player = Player(
            id: UUID(),
            name: trimmed,
            classType: classType,
            level: level,
            specialization: spec.isEmpty ? nil : spec,
            guild: g.isEmpty ? nil : g,
            rating: rating,
            peakRating: rating,
            wins: 0,
            losses: 0,
            kills: 0,
            deaths: 0,
            assists: 0,
            isFavorite: false,
            createdAt: Date()
        )
        viewModel.addPlayer(player)
        viewModel.selectedPlayer = player
        dismiss()
    }
}
