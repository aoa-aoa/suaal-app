import SwiftUI

/// Pass-and-play. Everyone gets the same word except one player, who gets a
/// closely related one. In the default mode nobody is told they're the
/// imposter: they have to work it out from the clues.
struct ImposterView: View {
    @Environment(Store.self) private var store
    @Environment(\.scenePhase) private var phase
    @Environment(\.dynamicTypeSize) private var typeSize

    private enum Stage { case setup, pass, clues, forgot, vote, result }

    @State private var stage: Stage = .setup
    @State private var names = ["Player 1", "Player 2", "Player 3", "Player 4"]
    @State private var picked: Set<GameCategory> = [.sahaba, .prophets]
    @State private var tellImposter = false
    @State private var pair = GameContent.pairs[0]
    @State private var swapped = false
    @State private var imposter = 0
    @State private var turn = 0
    @State private var showing = false
    @State private var starter = 0
    @State private var accused: Int?
    @State private var scores: [Int] = []
    @State private var left = 0             // seconds of clues, kept while someone looks again
    @State private var clockRun = 0
    @State private var looking: Int?        // who is looking at their word again

    private let world = Game.imposter.world
    private var groupWord: String { swapped ? pair.b : pair.a }
    private var imposterWord: String { swapped ? pair.a : pair.b }

    var body: some View {
        Group {
            switch stage {
            case .setup: setup
            case .pass: pass
            case .clues: clues
            case .forgot: forgot
            case .vote: vote
            case .result: result
            }
        }
        .onChange(of: phase) { _, now in
            if now != .active { showing = false }       // not in the app switcher
        }
        .onAppear {
            if let last = store.data.players, last.count >= 3 { names = last }
        }
    }

    private func name(_ index: Int) -> String {
        let trimmed = names[index].trimmingCharacters(in: .whitespaces)
        return trimmed.isEmpty ? "Player \(index + 1)" : trimmed
    }

    // MARK: Setup

    private var setup: some View {
        GameScreen(title: "Imposter", world: world) {
            displayText("Who’s playing?", size: 36).accessibilityAddTraits(.isHeader)
            VStack(spacing: 8) {
                ForEach(names.indices, id: \.self) { index in
                    HStack(spacing: Space.xs) {
                        TextField("Player \(index + 1)", text: nameBinding(index), prompt: Text(verbatim: "Player \(index + 1)").foregroundStyle(Lamp.cream.opacity(0.8)))
                            .font(.system(.body, weight: .semibold))
                            .textInputAutocapitalization(.words)
                            .autocorrectionDisabled()
                            .submitLabel(.done)
                            .padding(.horizontal, Space.md)
                            .frame(minHeight: 50)
                            .background(world.frame, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                        if names.count > 3 && index == names.count - 1 {
                            Button { names.removeLast() } label: {
                                Image(systemName: "minus").iconSize(.title3).frame(minWidth: 48, minHeight: 48).contentShape(Rectangle())
                            }
                            .accessibilityLabel("Remove last player")
                        }
                    }
                }
                if names.count < 10 {
                    WallButton("Add a player", icon: "plus") { names.append("Player \(names.count + 1)") }
                }
            }
            gameHeading("Word packs")
            CategoryPicker(picked: $picked, world: world)
            gameHeading("The imposter")
            Flow {
                GameChip(label: "Doesn’t know (harder)", on: !tellImposter, world: world) { tellImposter = false }
                GameChip(label: "Is told, gets a hint", on: tellImposter, world: world) { tellImposter = true }
            }
        } buttons: {
            WallButton("Start the game", main: true) {
                scores = names.map { _ in 0 }
                store.data.players = names
                deal()
            }
        }
    }

    /// Safe even if a row disappears while its field is being edited.
    private func nameBinding(_ index: Int) -> Binding<String> {
        Binding(
            get: { index < names.count ? names[index] : "" },
            set: { if index < names.count { names[index] = $0 } }
        )
    }

    // MARK: Passing the phone

    /// Nothing here animates, so the next name can't be glimpsed.
    private var pass: some View {
        GameScreen(
            title: "Imposter", world: world, progress: Double(turn + 1) / Double(names.count),
            detail: "\(turn + 1)/\(names.count)", centred: true, asks: true
        ) {
            if showing {
                secret(turn)
            } else {
                displayText("Pass the phone to \(name(turn))", size: 44).fixedSize(horizontal: false, vertical: true)
                Text(verbatim: "Make sure nobody else can see.").font(.system(.title3))
            }
        } buttons: {
            if showing {
                WallButton(turn + 1 < names.count ? "Hide and pass on" : "Hide and start", main: true) {
                    showing = false
                    if turn + 1 < names.count { turn += 1 } else { startClues() }
                }
            } else {
                WallButton("I’m \(name(turn)), show me", main: true) { showing = true }
            }
        }
    }

    private func secret(_ player: Int) -> some View {
        let told = player == imposter && tellImposter
        let word = told ? "You’re the imposter" : (player == imposter ? imposterWord : groupWord)
        let note = told ? "Hint: it’s similar to \(imposterWord). Blend in!" : "Remember it. Don’t say it out loud."
        return VStack(spacing: 8) {
            Text(verbatim: "\(name(player)), this is for you").font(.system(.title3))
            BigWord(word: word, largest: 96).frame(height: 210)
            Text(verbatim: note).font(.system(.title3)).fixedSize(horizontal: false, vertical: true)
        }
        // Never read out just by landing on it, as the whole room could hear.
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(name(player)), your secret is on the screen.")
        .accessibilityHint("Double tap to hear it. Use headphones if the others are near.")
        .accessibilityAddTraits(.isButton)
        .accessibilityAction { AccessibilityNotification.Announcement("\(word). \(note)").post() }
    }

    /// A private second look, without spoiling the round.
    private var forgot: some View {
        GameScreen(title: "Imposter", world: world, centred: looking != nil) {
            if let looking {
                if showing {
                    secret(looking)
                } else {
                    displayText("Pass the phone to \(name(looking))", size: 44).fixedSize(horizontal: false, vertical: true)
                    Text(verbatim: "Make sure nobody else can see.").font(.system(.title3))
                }
            } else {
                displayText("Who forgot?", size: 36).accessibilityAddTraits(.isHeader)
                Text(verbatim: "The clock has stopped.").font(.system(.body))
                VStack(spacing: 0) {
                    ForEach(names.indices, id: \.self) { index in
                        Button { looking = index } label: {
                            row {
                                Text(verbatim: name(index))
                                Spacer(minLength: 0)
                                Image(systemName: "chevron.right").iconSize(.footnote)
                            }
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(PressStyle())
                    }
                }
            }
        } buttons: {
            if let looking, !showing {
                WallButton("I’m \(name(looking)), show me", main: true) { showing = true }
            }
            WallButton(showing ? "Hide and carry on" : "Back to the clues", main: showing) {
                showing = false
                looking = nil
                stage = .clues
            }
        }
    }

    // MARK: Clues and vote

    private func startClues() {
        left = names.count * 20
        stage = .clues
    }

    private var clues: some View {
        GameScreen(title: "Imposter", world: world, asks: true) {
            displayText("\(name(starter)) goes first", size: 36).fixedSize(horizontal: false, vertical: true).accessibilityAddTraits(.isHeader)
            if left > 0 {
                GameClock(seconds: left, onEnd: {
                    Haptic.good()
                    left = 0
                }) { now in
                    Text(verbatim: clock(Double(now)))
                        .font(.custom(FontName.display, fixedSize: 88))
                        .foregroundStyle(Lamp.glow)
                        .frame(maxWidth: .infinity)
                        .onChange(of: now) { if now > 0 { left = now } }
                }
                .id(clockRun)
            } else {
                VStack(spacing: 10) {
                    displayText("Time to vote", size: 48).foregroundStyle(Lamp.glow).fixedSize(horizontal: false, vertical: true)
                    GameChip(label: "Add 30 seconds", on: false, world: world) {
                        left = 30
                        clockRun += 1
                    }
                }
                .frame(maxWidth: .infinity)
            }
            Text(verbatim: "Take turns giving one true fact. Not too obvious, or the imposter will catch on.")
                .font(.system(.body))
                .fixedSize(horizontal: false, vertical: true)
            VStack(spacing: 0) {
                ForEach(0..<names.count, id: \.self) { step in
                    row {
                        Text(verbatim: "\(step + 1)").foregroundStyle(Lamp.glow).frame(minWidth: 24, alignment: .leading)
                        Text(verbatim: name((starter + step) % names.count))
                        Spacer(minLength: 0)
                    }
                    .accessibilityElement(children: .combine)
                }
            }
            if typeSize.isAccessibilitySize { forgotButton }        // leaves room for the clock
        } buttons: {
            WallButton("We’re ready to vote", main: true) { stage = .vote }
            if !typeSize.isAccessibilitySize { forgotButton }
        }
    }

    private var forgotButton: some View { WallButton("Forgotten yours?") { stage = .forgot } }

    private func row(@ViewBuilder _ content: () -> some View) -> some View {
        HStack(spacing: 12) { content() }
            .font(.system(.title3, weight: .semibold))
            .multilineTextAlignment(.leading)
            .padding(.vertical, 10)
            .frame(minHeight: 54)
            .overlay(alignment: .top) { Rectangle().fill(Color.white.opacity(0.18)).frame(height: 1) }
    }

    private var vote: some View {
        GameScreen(title: "Imposter", world: world, asks: true) {
            displayText("Who is the imposter?", size: 36).fixedSize(horizontal: false, vertical: true).accessibilityAddTraits(.isHeader)
            Text(verbatim: "On three, everyone points. Then tap the name most people chose.")
                .font(.system(.body))
                .fixedSize(horizontal: false, vertical: true)
            VStack(spacing: 0) {
                ForEach(names.indices, id: \.self) { index in
                    let on = accused == index
                    Button {
                        Haptic.tap()
                        accused = index
                    } label: {
                        row {
                            Text(verbatim: name(index))
                            Spacer(minLength: 0)
                            if on { Image(systemName: "checkmark").iconSize(.title3, .bold) }
                        }
                        .padding(.horizontal, on ? 18 : 0)
                        .foregroundStyle(on ? world.frame : Lamp.cream)
                        .background(on ? Lamp.cream : .clear, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(PressStyle())
                    .accessibilityAddTraits(on ? .isSelected : [])
                }
            }
        } buttons: {
            WallButton(accused.map { "Reveal \(name($0))" } ?? "Pick a name", main: accused != nil) {
                stage = .result
                let caught = accused == imposter
                if caught { Haptic.good() } else { Haptic.bad() }
                for index in scores.indices where (index == imposter) != caught { scores[index] += caught ? 1 : 2 }
                store.earn(10)
            }
            .disabled(accused == nil)
        }
    }

    private var result: some View {
        GameScreen(title: "Imposter", world: world) {
            displayText(accused == imposter ? "You caught \(name(imposter))!" : "\(name(imposter)) got away!", size: 40)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            word("Everyone had", groupWord)
            word("\(name(imposter)) had", imposterWord)
            gameHeading("What links them")
            Text(verbatim: pair.link.glued).font(.system(.title3, design: .serif)).fixedSize(horizontal: false, vertical: true)
            gameHeading("Points so far")
            VStack(spacing: 0) {
                ForEach(scores.indices.sorted { (scores[$1], $0) < (scores[$0], $1) }, id: \.self) { index in
                    row {
                        Text(verbatim: name(index))
                        Spacer(minLength: 0)
                        Text(verbatim: "\(scores[index])").foregroundStyle(Lamp.glow).monospacedDigit()
                    }
                    .accessibilityElement(children: .combine)
                }
            }
            Text(verbatim: "Catch the imposter and everyone else gets 1. Get away and the imposter gets 2.").font(.system(.subheadline)).fixedSize(horizontal: false, vertical: true)
        } buttons: {
            WallButton("Play again", main: true, action: deal)
            WallButton("Change players") { stage = .setup }
        }
    }

    private func word(_ label: String, _ word: String) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(verbatim: label).font(.system(.body))
            displayText(word, size: 34).foregroundStyle(Lamp.glow).fixedSize(horizontal: false, vertical: true)
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(world.frame, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .accessibilityElement(children: .combine)
    }

    private func deal() {
        // Any pair not played yet comes first.
        let pool = GameContent.pairs.filter { picked.contains($0.category) }
        let keys = pool.map(\.key)
        let next = store.wordDeck(keys).first { $0 != pair.key }
        pair = pool.first { $0.key == next } ?? pool[0]
        store.played(pair.key, from: keys)
        swapped = Bool.random()
        imposter = Int.random(in: 0..<names.count)
        starter = Int.random(in: 0..<names.count)
        turn = 0
        showing = false
        accused = nil
        looking = nil
        stage = .pass
    }
}

struct WordTile: View {
    let label: String
    let word: String

    var body: some View {
        VStack(spacing: 6) {
            Txt(label, .label, color: Palette.gold)
            Txt(word, .question, color: Palette.cream, align: .center)
        }
        .padding(Space.sm)
        .frame(maxWidth: .infinity, minHeight: 110)
        .background(Palette.green, in: RoundedRectangle(cornerRadius: Radius.md, style: .continuous))
    }
}
