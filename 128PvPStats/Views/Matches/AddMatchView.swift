//
//  AddMatchView.swift
//  128PvPStats
//

import SwiftUI

struct AddMatchView: View {
    @ObservedObject var viewModel: PvPStatsViewModel
    let player: Player
    var existingMatch: Match?

    @Environment(\.dismiss) private var dismiss

    @State private var gameMode: GameMode = .arena
    @State private var date = Date()
    @State private var result: MatchResult = .victory
    @State private var opponentName = ""
    @State private var opponentClass: ClassType?
    @State private var myKills = 0
    @State private var myDeaths = 0
    @State private var myAssists = 0
    @State private var damage = 0
    @State private var healing = 0
    @State private var interrupts = 0
    @State private var crowdControl = 0
    @State private var durationMinutes = 3
    @State private var ratingChange = 0
    @State private var notes = ""
    @State private var isFavorite = false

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
                        Picker("Mode", selection: $gameMode) {
                            ForEach(GameMode.allCases, id: \.self) { mode in
                                Label(mode.rawValue, systemImage: mode.icon).tag(mode)
                            }
                        }
                        .accentColor(.pvpInterface)

                        DatePicker("Date & time", selection: $date, displayedComponents: [.date, .hourAndMinute])
                            .accentColor(.pvpInterface)

                        Picker("Result", selection: $result) {
                            ForEach(MatchResult.allCases, id: \.self) { res in
                                Label(res.rawValue, systemImage: res.icon).tag(res)
                            }
                        }
                        .pickerStyle(.segmented)
                    }
                    .listRowBackground(formSectionBackground)

                    Section(header: Text("Opponent").foregroundColor(.gray)) {
                        TextField("Opponent or team name", text: $opponentName)
                            .foregroundColor(.white)
                            .accentColor(.pvpInterface)

                        Picker("Opponent class", selection: $opponentClass) {
                            Text("Not specified").tag(nil as ClassType?)
                            ForEach(ClassType.allCases, id: \.self) { classType in
                                Text(classType.rawValue).tag(classType as ClassType?)
                            }
                        }
                        .accentColor(.pvpInterface)
                    }
                    .listRowBackground(formSectionBackground)

                    Section(header: Text("My stats").foregroundColor(.gray)) {
                        HStack {
                            Text("Kills")
                            Spacer()
                            Stepper("\(myKills)", value: $myKills, in: 0 ... 50)
                        }

                        HStack {
                            Text("Deaths")
                            Spacer()
                            Stepper("\(myDeaths)", value: $myDeaths, in: 0 ... 50)
                        }

                        HStack {
                            Text("Assists")
                            Spacer()
                            Stepper("\(myAssists)", value: $myAssists, in: 0 ... 50)
                        }

                        HStack {
                            Text("Damage")
                            Spacer()
                            TextField("", value: $damage, format: .number)
                                .keyboardType(.numberPad)
                                .frame(width: 100)
                                .multilineTextAlignment(.trailing)
                        }

                        HStack {
                            Text("Healing")
                            Spacer()
                            TextField("", value: $healing, format: .number)
                                .keyboardType(.numberPad)
                                .frame(width: 100)
                                .multilineTextAlignment(.trailing)
                        }

                        HStack {
                            Text("Interrupts")
                            Spacer()
                            Stepper("\(interrupts)", value: $interrupts, in: 0 ... 50)
                        }

                        HStack {
                            Text("Crowd control")
                            Spacer()
                            Stepper("\(crowdControl)", value: $crowdControl, in: 0 ... 50)
                        }
                    }
                    .listRowBackground(formSectionBackground)

                    Section(header: Text("Details").foregroundColor(.gray)) {
                        HStack {
                            Text("Duration (min)")
                            Spacer()
                            Stepper("\(durationMinutes)", value: $durationMinutes, in: 1 ... 60, step: 1)
                        }

                        HStack {
                            Text("Rating change")
                            Spacer()
                            Stepper("\(ratingChange)", value: $ratingChange, in: -50 ... 50, step: 5)
                        }

                        TextEditor(text: $notes)
                            .frame(height: 80)
                            .foregroundColor(.white)
                            .accentColor(.pvpInterface)
                            .scrollContentBackground(.hidden)
                    }
                    .listRowBackground(formSectionBackground)

                    Section {
                        Toggle("Add to favorites", isOn: $isFavorite)
                            .tint(.pvpVictory)
                    }
                    .listRowBackground(formSectionBackground)
                }
                .scrollContentBackground(.hidden)
                .listSectionSeparatorTint(.pvpInterface.opacity(0.35))
                .onAppear {
                    if let m = existingMatch {
                        gameMode = m.gameMode
                        date = m.date
                        result = m.result
                        opponentName = m.opponentName
                        opponentClass = m.opponentClass
                        myKills = m.myStats.kills
                        myDeaths = m.myStats.deaths
                        myAssists = m.myStats.assists
                        damage = m.myStats.damage
                        healing = m.myStats.healing
                        interrupts = m.myStats.interrupts
                        crowdControl = m.myStats.crowdControl
                        durationMinutes = max(1, m.duration / 60)
                        ratingChange = m.ratingChange
                        notes = m.notes ?? ""
                        isFavorite = m.isFavorite
                    }
                }
            }
            .preferredColorScheme(.dark)
            .navigationTitle(existingMatch == nil ? "New match" : "Edit match")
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
                    Button("Save match") { save() }
                        .foregroundColor(.pvpVictory)
                        .disabled(opponentName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
        .foregroundColor(.white)
    }

    private func resolvedNewRating() -> Int {
        if let existing = existingMatch {
            let pre = existing.newRating - existing.ratingChange
            return pre + ratingChange
        }
        let current = viewModel.players.first(where: { $0.id == player.id })?.rating ?? player.rating
        return current + ratingChange
    }

    private func save() {
        let opp = opponentName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !opp.isEmpty else { return }

        let stats = PlayerStats(
            id: existingMatch?.myStats.id ?? UUID(),
            kills: myKills,
            deaths: myDeaths,
            assists: myAssists,
            damage: damage,
            healing: healing,
            interrupts: interrupts,
            crowdControl: crowdControl
        )

        let trimmedNotes = notes.trimmingCharacters(in: .whitespacesAndNewlines)
        let match = Match(
            id: existingMatch?.id ?? UUID(),
            date: date,
            gameMode: gameMode,
            result: result,
            playerId: player.id,
            playerName: player.name,
            opponentName: opp,
            opponentClass: opponentClass,
            teamMembers: existingMatch?.teamMembers ?? [],
            opponents: existingMatch?.opponents ?? [],
            myStats: stats,
            duration: durationMinutes * 60,
            ratingChange: ratingChange,
            newRating: resolvedNewRating(),
            notes: trimmedNotes.isEmpty ? nil : trimmedNotes,
            isFavorite: isFavorite,
            createdAt: existingMatch?.createdAt ?? Date()
        )

        if existingMatch != nil {
            viewModel.updateMatch(match)
        } else {
            viewModel.addMatch(match)
        }
        dismiss()
    }
}
