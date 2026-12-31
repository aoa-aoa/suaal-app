import SwiftUI

/// Pass-and-play. Everyone gets the same name except one player, who gets a
/// closely related one. In the default mode nobody is told they're the
/// imposter: they have to work it out from the clues.
struct ImposterView: View {
    @Environment(Store.self) private var store
    @Environment(\.scenePhase) private var phase

    private enum Stage { case setup, pass, clues, vote, result }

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

    private let world = Game.imposter.world
    private var groupWord: String { swapped ? pair.b : pair.a }
    private var imposterWord: String { swapped ? pair.a : pair.b }

    var body: some View {
        Group {
            switch stage {
            case .setup: setup
            case .pass: pass
            case .clues: clues
            case .vote: vote
            case .result: result
            }
        }
        .onChange(of: phase) { _, now in
            if now != .active { showing = false }       // not in the app switcher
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
                        TextField("Player \(index + 1)", text: nameBinding(index))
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
            WallButton("Start the game", main: true, action: deal)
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
                secret
            } else {
                displayText("Pass the phone to \(name(turn))", size: 44).fixedSize(horizontal: false, vertical: true)
                Text(verbatim: "Make sure nobody else can see.").font(.system(.title3))
            }
        } buttons: {
            if showing {
                WallButton(turn + 1 < names.count ? "Hide and pass on" : "Hide and start", main: true) {
                    showing = false
                    if turn + 1 < names.count { turn += 1 } else { stage = .clues }
                }
            } else {
                WallButton("I’m \(name(turn)), show me", main: true) { showing = true }
            }
        }
    }

    private var secret: some View {
        VStack(spacing: 8) {
            Text(verbatim: "\(name(turn)), \(secretIsName ? "your name is" : "this is for you")").font(.system(.title3))
            BigWord(word: secretWord, largest: 96).frame(height: 210)
            Text(verbatim: secretNote).font(.system(.title3)).fixedSize(horizontal: false, vertical: true)
        }
        // Never read out just by landing on it, as the whole room could hear.
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(name(turn)), your secret is on the screen.")
        .accessibilityHint("Double tap to hear it. Use headphones if the others are near.")
        .accessibilityAddTraits(.isButton)
        .accessibilityAction { AccessibilityNotification.Announcement("\(secretWord). \(secretNote)").post() }
    }

    private var secretIsName: Bool { turn != imposter || !tellImposter }

    private var secretWord: String {
        if turn != imposter { return groupWord }
        return tellImposter ? "You’re the imposter" : imposterWord
    }

    private var secretNote: String {
        if !secretIsName { return "Hint: it’s similar to \(imposterWord). Blend in!" }
        return "Remember it. Don’t say it out loud."
    }

    // MARK: Clues and vote

    private var clues: some View {
        GameScreen(title: "Imposter", world: world, asks: true) {
            displayText("\(name(starter)) goes first", size: 36).fixedSize(horizontal: false, vertical: true).accessibilityAddTraits(.isHeader)
            Text(verbatim: "Take turns giving one true fact. Not too obvious, or the imposter will catch on.")
                .font(.system(.body))
                .fixedSize(horizontal: false, vertical: true)
            GameClock(seconds: names.count * 20, onEnd: { Haptic.good() }) { left in
                Text(verbatim: clock(Double(left)))
                    .font(.custom(FontName.display, fixedSize: 88))
                    .foregroundStyle(Lamp.glow)
                    .frame(maxWidth: .infinity)
            }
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
        } buttons: {
            WallButton("We’re ready to vote", main: true) { stage = .vote }
        }
    }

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
                if accused == imposter { Haptic.good() } else { Haptic.bad() }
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
        let pool = GameContent.pairs.filter { picked.contains($0.category) && $0 != pair }
        pair = pool.randomElement() ?? GameContent.pairs[0]
        swapped = Bool.random()
        imposter = Int.random(in: 0..<names.count)
        starter = Int.random(in: 0..<names.count)
        turn = 0
        showing = false
        accused = nil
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
