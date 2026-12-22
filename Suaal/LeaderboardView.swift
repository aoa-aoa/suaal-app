import SwiftUI

/// Worldwide, plus private leagues you join with a code. The other players are
/// samples until there are accounts and a server.
struct LeaderboardView: View {
    @Environment(Store.self) private var store
    @State private var worldwide = true
    @State private var openLeague: League?
    @State private var creating = false
    @State private var joining = false
    @State private var typed = ""
    @State private var problem = false

    private static let world = [("Player A", 1240), ("Player B", 980), ("Player C", 715), ("Player D", 430), ("Player E", 260), ("Player F", 145), ("Player G", 60)]

    var body: some View {
        Page(title: "Leaderboard") {
            Picker("Leaderboard", selection: $worldwide) {
                Text("Worldwide").tag(true)
                Text("My leagues").tag(false)
            }
            .pickerStyle(.segmented)
            if worldwide {
                Txt("Prize on 15 January. Free to enter.", .bodyStrong, color: Palette.goldDeep)
                Standings(players: Self.world)
            } else {
                leagues
            }
            Txt("The other players are samples for now.", .small, color: Palette.muted)
        } footer: {
            if !worldwide {
                AppButton("Create a league", icon: "plus") {
                    typed = ""
                    creating = true
                }
                AppButton("Join with a code", tone: .light) {
                    typed = ""
                    joining = true
                }
            }
        }
        .sheet(item: $openLeague) { LeagueView(league: $0) }
        .alert("Name your league", isPresented: $creating) {
            TextField("Family, Friday friends...", text: $typed)
            Button("Create") {
                let name = typed.trimmingCharacters(in: .whitespacesAndNewlines)
                openLeague = store.createLeague(name.isEmpty ? "My league" : name)
            }
            Button("Cancel", role: .cancel) {}
        }
        .alert("Join a league", isPresented: $joining) {
            TextField("6-character code", text: $typed)
            Button("Join") { problem = !store.joinLeague(typed) }
            Button("Cancel", role: .cancel) {}
        }
        .alert("That code didn't work", isPresented: $problem) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Codes have six letters or numbers, and you can only join a league once.")
        }
    }

    @ViewBuilder private var leagues: some View {
        if store.data.leagues.isEmpty {
            CardBox {
                Txt("Play against people you know", .heading)
                Txt("Start a league for your family, friends or masjid. Share the code, and see who comes out on top.", .body, color: Palette.muted)
            }
        }
        ForEach(store.data.leagues) { league in
            WideBox(icon: "person.3.fill", title: league.name, detail: "Code \(league.code)", trailing: "Open") { openLeague = league }
        }
    }
}

struct LeagueView: View {
    let league: League

    private static let friends = [("Friend A", 185), ("Friend B", 120), ("Friend C", 45)]

    var body: some View {
        Page(title: league.name) {
            CardBox(fill: Palette.green, border: Palette.gold) {
                Txt("League code", .small, color: Palette.goldSoft)
                Text(verbatim: league.code)
                    .font(.system(size: 34, weight: .bold, design: .monospaced))
                    .foregroundStyle(Palette.white)
                ShareLink(item: "Join my Suaal league, \(league.name). The code is \(league.code).") {
                    Label("Invite people", systemImage: "square.and.arrow.up")
                        .font(TextStyle.bodyStrong.font)
                        .foregroundStyle(Palette.gold)
                        .frame(minHeight: 44)
                }
            }
            Standings(players: Self.friends)
            Txt("The other players are samples for now.", .small, color: Palette.muted)
        } footer: {
            EmptyView()
        }
    }
}

struct Standings: View {
    let players: [(String, Int)]
    @Environment(Store.self) private var store

    private struct Row: Identifiable {
        let id: String
        let points: Int
        let isMe: Bool
    }

    private var rows: [Row] {
        var all = players.map { Row(id: $0.0, points: $0.1, isMe: false) }
        let me = store.data.name.isEmpty ? "You" : store.data.name + " (you)"
        all.append(Row(id: me, points: store.data.points, isMe: true))
        return all.sorted { $0.points > $1.points }
    }

    var body: some View {
        VStack(spacing: 0) {
            ForEach(Array(rows.enumerated()), id: \.element.id) { index, row in
                HStack(spacing: Space.md) {
                    Txt("\(index + 1)", .question, color: Palette.goldDeep).frame(width: 30)
                    Txt(row.id, row.isMe ? .bodyStrong : .body)
                    Spacer()
                    Txt("\(row.points)", .bodyStrong)
                }
                .padding(.horizontal, Space.md)
                .padding(.vertical, Space.sm)
                .background(row.isMe ? Palette.goldSoft : Palette.card)
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: Radius.lg, style: .continuous))
    }
}
