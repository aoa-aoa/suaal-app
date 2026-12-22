import SwiftUI

/// Suaal picks a Companion. Ask yes or no questions, then guess. Name cards
/// only, never pictures.
struct GuessWhoView: View {
    @Environment(Store.self) private var store
    @State private var secret = GameContent.people[0]
    @State private var asked: [String: Bool] = [:]
    @State private var ruledOut: Set<String> = []
    @State private var guess: String?
    @State private var wrong = 0
    @State private var won = false

    private let columns = [GridItem(.adaptive(minimum: 100), spacing: Space.xs)]
    private var remaining: Int { GameContent.people.count - ruledOut.count }

    var body: some View {
        Page(title: "Guess Who", camp: true) {
            if won { winPage } else { board }
        } footer: {
            if won {
                AppButton("Play again", icon: "arrow.clockwise", action: deal)
            } else {
                AppButton(guess.map { "Guess \($0)" } ?? "Pick a name to guess", disabled: guess == nil, action: check)
            }
        }
        .onAppear(perform: deal)
        .animation(.spring(duration: 0.35), value: ruledOut)
        .animation(.spring(duration: 0.35), value: won)
    }

    @ViewBuilder private var board: some View {
        SamiSays(prompt, happy: wrong == 0)
        LazyVGrid(columns: columns, spacing: Space.xs) {
            ForEach(GameContent.people) { person in
                nameCard(person)
            }
        }
        Txt("Ask a question", .heading)
        Flow {
            ForEach(GameContent.clues, id: \.id) { clue in
                clueChip(clue.id, clue.ask)
            }
        }
    }

    private var prompt: String {
        if wrong > 0 { return "Not them. Keep going!" }
        return asked.isEmpty ? "I'm thinking of a Companion." : "\(remaining) left."
    }

    private func nameCard(_ person: GameContent.Person) -> some View {
        let out = ruledOut.contains(person.id)
        let chosen = guess == person.id
        let shape = RoundedRectangle(cornerRadius: Radius.sm, style: .continuous)
        return Button {
            Haptic.tap()
            guess = chosen ? nil : person.id
        } label: {
            VStack(spacing: 6) {
                LogoMark(height: 30)
                Txt(person.id, .small, color: Palette.cream, align: .center)
            }
            .padding(Space.xs)
            .frame(maxWidth: .infinity, minHeight: 92)
            .background(chosen ? Palette.greenMid : Palette.green, in: shape)
            .overlay(shape.strokeBorder(Palette.gold.opacity(chosen ? 1 : 0.35), lineWidth: chosen ? 3 : 1))
            .opacity(out ? 0.18 : 1)
            .rotation3DEffect(.degrees(out ? 50 : 0), axis: (x: 1, y: 0, z: 0))
        }
        .buttonStyle(PressStyle())
        .disabled(out)
        .accessibilityValue(out ? "Ruled out" : "")
    }

    private func clueChip(_ id: String, _ ask: String) -> some View {
        let reply = asked[id]
        let label = reply.map { ask + ($0 ? "  Yes" : "  No") } ?? ask
        return Chip(label: label, selected: reply != nil) {
            guard asked[id] == nil else { return }
            let yes = secret.facts.contains(id)
            asked[id] = yes
            wrong = 0
            for person in GameContent.people where person.facts.contains(id) != yes {
                ruledOut.insert(person.id)
            }
            if let current = guess, ruledOut.contains(current) { guess = nil }
        }
    }

    private var winPage: some View {
        VStack(spacing: Space.md) {
            SamiView(size: 170)
            Txt("It was \(secret.id)!", .hero, align: .center)
            Txt("You asked \(asked.count) questions.", .heading, color: Palette.goldDeep, align: .center)
            CardBox(fill: Palette.goldSoft, border: Palette.gold) { Txt(secret.about, .story) }
        }
        .frame(maxWidth: .infinity)
    }

    private func deal() {
        secret = GameContent.people.randomElement() ?? GameContent.people[0]
        asked = [:]
        ruledOut = []
        guess = nil
        wrong = 0
        won = false
    }

    private func check() {
        guard let name = guess else { return }
        if name == secret.id {
            Haptic.good()
            won = true
            store.earn(max(5, 15 - asked.count))
        } else {
            Haptic.bad()
            wrong += 1
            ruledOut.insert(name)
            guess = nil
        }
    }
}
