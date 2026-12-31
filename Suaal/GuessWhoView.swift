import SwiftUI

/// Suaal picks a Companion. Ask yes or no questions, then guess. Names only,
/// never pictures.
struct GuessWhoView: View {
    @Environment(Store.self) private var store
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var secret = GameContent.people.randomElement() ?? GameContent.people[0]
    @State private var asked: [String: Bool] = [:]
    @State private var order: [String] = []         // the newest question first
    @State private var ruledOut: Set<String> = []
    @State private var guess: String?
    @State private var missed: String?              // the last wrong guess, until the next question
    @State private var won = false

    private let world = Game.guessWho.world
    private var remaining: Int { GameContent.people.count - ruledOut.count }

    var body: some View {
        if won { winPage } else { board }
    }

    private var board: some View {
        GameScreen(title: "Guess Who", world: world, asks: !asked.isEmpty) {
            displayText(prompt, size: 32).fixedSize(horizontal: false, vertical: true).accessibilityAddTraits(.isHeader)
            LazyVGrid(columns: [GridItem(.adaptive(minimum: typeSize.isAccessibilitySize ? 220 : 100), spacing: 8)], spacing: 8) {
                ForEach(GameContent.people) { nameCard($0) }
            }
            gameHeading("Ask a question")
            Flow {
                ForEach(GameContent.clues.filter { asked[$0.id] == nil }, id: \.id) { clue in
                    Button { ask(clue.id) } label: { question(clue.ask, nil) }.buttonStyle(PressStyle())
                }
                ForEach(order, id: \.self) { id in
                    question(GameContent.clues.first { $0.id == id }?.ask ?? "", asked[id]).accessibilityElement(children: .combine)
                }
            }
        } buttons: {
            WallButton(guess.map { "Guess \($0)" } ?? "Pick a name to guess", main: guess != nil, action: check)
                .disabled(guess == nil)
        }
        .animation(reduceMotion ? nil : .spring(duration: 0.35), value: ruledOut)
    }

    private var prompt: String {
        let left = remaining == 1 ? "1 name left" : "\(remaining) names left"
        if let missed { return "Not \(missed). \(left)" }
        guard let last = order.first, let yes = asked[last] else { return "Who is Suaal thinking of?" }
        return "\(yes ? "Yes" : "No"). \(left)"
    }

    /// A ruled-out name fades back. It's never crossed out.
    private func nameCard(_ person: GameContent.Person) -> some View {
        let out = ruledOut.contains(person.id)
        let chosen = guess == person.id
        return Button {
            Haptic.tap()
            guess = chosen ? nil : person.id
        } label: {
            Text(verbatim: person.id)
                .font(.system(.callout, weight: .semibold))
                .multilineTextAlignment(.center)
                .foregroundStyle(out ? Color(hex: 0xD5D8BE) : (chosen ? Lamp.ink : Color(hex: 0x26300C)))
                .padding(.horizontal, 5)
                .padding(.vertical, 6)
                .frame(maxWidth: .infinity, minHeight: 62)
                .background(out ? world.frame : (chosen ? Lamp.glow : Lamp.cream), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
        .buttonStyle(PressStyle())
        .disabled(out)
        .accessibilityValue(out ? "Ruled out" : "")
        .accessibilityAddTraits(chosen ? .isSelected : [])
    }

    private func question(_ ask: String, _ reply: Bool?) -> some View {
        HStack(spacing: 8) {
            Text(verbatim: ask.glued)
            if let reply { Text(verbatim: reply ? "Yes" : "No").foregroundStyle(Lamp.glow) }
        }
        .font(.system(.callout, weight: .semibold))
        .multilineTextAlignment(.leading)
        .foregroundStyle(reply == nil ? Color(hex: 0x26300C) : Lamp.cream)
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .frame(minHeight: 46)
        .background(reply == nil ? Lamp.cream : world.frame, in: RoundedRectangle(cornerRadius: 23, style: .continuous))
    }

    private var winPage: some View {
        GameScreen(title: "Guess Who", world: world, centred: true) {
            Text(verbatim: "It was").font(.system(.title3))
            BigWord(word: secret.id, largest: 96).frame(height: 190)
            Text(verbatim: secret.about.glued).font(.system(.title3, design: .serif)).fixedSize(horizontal: false, vertical: true)
            Text(verbatim: asked.count == 1 ? "You asked 1 question." : "You asked \(asked.count) questions.")
                .font(.system(.body, weight: .semibold))
                .foregroundStyle(Lamp.glow)
        } buttons: {
            WallButton("Play again", main: true, action: deal)
        }
    }

    private func ask(_ id: String) {
        guard asked[id] == nil else { return }
        Haptic.tap()
        let yes = secret.facts.contains(id)
        asked[id] = yes
        order.insert(id, at: 0)
        missed = nil
        for person in GameContent.people where person.facts.contains(id) != yes {
            ruledOut.insert(person.id)
        }
        if let current = guess, ruledOut.contains(current) { guess = nil }
        AccessibilityNotification.Announcement(prompt).post()
    }

    private func deal() {
        secret = GameContent.people.filter { $0.id != secret.id }.randomElement() ?? GameContent.people[0]
        asked = [:]
        order = []
        ruledOut = []
        guess = nil
        missed = nil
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
            missed = name
            ruledOut.insert(name)
            guess = nil
        }
    }
}
