import SwiftUI

/// Pass-and-play. Everyone gets the same name except one player, who gets a
/// closely related one. In the default mode nobody is told they're the
/// imposter: they have to work it out from the clues.
struct ImposterView: View {
    @Environment(Store.self) private var store
    @Environment(\.dismiss) private var dismiss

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

    private var groupWord: String { swapped ? pair.b : pair.a }
    private var imposterWord: String { swapped ? pair.a : pair.b }

    var body: some View {
        Page(title: "Imposter", camp: true) {
            switch stage {
            case .setup: setup
            case .pass: pass
            case .clues: clues
            case .vote: vote
            case .result: result
            }
        } footer: {
            footer
        }
        .animation(.spring(duration: 0.4), value: stage)
    }

    private func name(_ index: Int) -> String {
        let trimmed = names[index].trimmingCharacters(in: .whitespaces)
        return trimmed.isEmpty ? "Player \(index + 1)" : trimmed
    }

    // MARK: Setup

    @ViewBuilder private var setup: some View {
        Txt("Players", .heading)
        ForEach(names.indices, id: \.self) { index in
            HStack(spacing: Space.xs) {
                TextField("Player \(index + 1)", text: nameBinding(index))
                    .font(TextStyle.body.font)
                    .foregroundStyle(Palette.ink)
                    .textInputAutocapitalization(.words)
                    .autocorrectionDisabled()
                    .padding(.horizontal, Space.md)
                    .frame(minHeight: 48)
                    .background(Palette.card, in: RoundedRectangle(cornerRadius: Radius.sm, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: Radius.sm, style: .continuous).strokeBorder(Palette.line, lineWidth: 1))
                if names.count > 3 && index == names.count - 1 {
                    RoundButton(icon: "minus", label: "Remove last player") { names.removeLast() }
                }
            }
        }
        if names.count < 10 {
            AppButton("Add a player", icon: "plus", tone: .light) { names.append("Player \(names.count + 1)") }
        }
        Txt("Categories", .heading)
        CategoryPicker(picked: $picked)
        Txt("Imposter", .heading)
        Flow {
            Chip(label: "Doesn't know (harder)", selected: !tellImposter) { tellImposter = false }
            Chip(label: "Is told, gets a hint", selected: tellImposter) { tellImposter = true }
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

    @ViewBuilder private var pass: some View {
        VStack(spacing: Space.lg) {
            Txt("\(turn + 1) of \(names.count)", .label, color: Palette.goldDeep)
            Txt(showing ? name(turn) : "Pass the phone to \(name(turn))", .title, align: .center)
            SecretCard(showing: showing, word: secretWord, note: secretNote)
                .id(turn)
            Txt(showing ? "Remember it. Don't say it out loud." : "Make sure nobody else can see.", .body, color: Palette.muted, align: .center)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, Space.lg)
    }

    private var secretWord: String {
        if turn != imposter { return groupWord }
        return tellImposter ? "You're the imposter" : imposterWord
    }

    private var secretNote: String {
        if turn == imposter && tellImposter { return "Hint: it's similar to \(imposterWord). Blend in!" }
        return "Give one true fact when it's your turn."
    }

    // MARK: Clues and vote

    @ViewBuilder private var clues: some View {
        VStack(spacing: Space.md) {
            SamiSays("\(name(starter)) goes first!")
            CountdownRing(seconds: names.count * 20) { Haptic.good() }
            Txt("Take turns giving one true fact. Not too obvious, or the imposter will catch on.", .body, align: .center)
        }
        .frame(maxWidth: .infinity)
        CardBox {
            Txt("Order", .bodyStrong)
            ForEach(0..<names.count, id: \.self) { step in
                HStack(spacing: Space.sm) {
                    Txt("\(step + 1)", .bodyStrong, color: Palette.goldDeep).frame(width: 24)
                    Txt(name((starter + step) % names.count), .body)
                }
            }
        }
    }

    @ViewBuilder private var vote: some View {
        Txt("Who has the odd one?", .title)
        Txt("Count to three and point. Then tap the player with the most votes.", .body, color: Palette.muted)
        ForEach(names.indices, id: \.self) { index in
            OptionRow(title: name(index), icon: "person.fill", selected: accused == index) { accused = index }
        }
    }

    @ViewBuilder private var result: some View {
        let caught = accused == imposter
        VStack(spacing: Space.md) {
            SamiView(size: 150, happy: caught)
            Txt(caught ? "You caught the imposter!" : "The imposter got away!", .hero, align: .center)
            Txt("It was \(name(imposter)).", .heading, align: .center)
        }
        .frame(maxWidth: .infinity)
        HStack(spacing: Space.sm) {
            WordTile(label: "EVERYONE", word: groupWord)
            WordTile(label: "IMPOSTER", word: imposterWord)
        }
        CardBox(fill: Palette.goldSoft, border: Palette.gold) {
            Txt("What links them", .bodyStrong)
            Txt(pair.link, .body)
        }
    }

    // MARK: Footer

    @ViewBuilder private var footer: some View {
        switch stage {
        case .setup:
            AppButton("Start the game", icon: "play.fill", action: deal)
        case .pass:
            if showing {
                AppButton(turn + 1 < names.count ? "Hide and pass on" : "Hide and start", tone: .green) {
                    showing = false     // no animation, so the next name can't be glimpsed
                    if turn + 1 < names.count { turn += 1 } else { stage = .clues }
                }
            } else {
                AppButton("Show my name") { withAnimation(.spring(duration: 0.5)) { showing = true } }
            }
        case .clues:
            AppButton("We're ready to vote") { stage = .vote }
        case .vote:
            AppButton("Reveal", disabled: accused == nil) {
                stage = .result
                if accused == imposter { Haptic.good() } else { Haptic.bad() }
                store.earn(10)
            }
        case .result:
            AppButton("Play again", icon: "arrow.clockwise", action: deal)
            AppButton("Change players", tone: .light) { stage = .setup }
        }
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

struct SecretCard: View {
    let showing: Bool
    let word: String
    let note: String

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: 28, style: .continuous)
        ZStack {
            VStack {
                LogoMark(height: 110)
            }
            .frame(width: 260, height: 320)
            .background(Palette.green, in: shape)
            .overlay(shape.inset(by: 10).strokeBorder(Palette.gold.opacity(0.7), lineWidth: 1))
            .overlay(shape.strokeBorder(Palette.gold, lineWidth: 2))
            .opacity(showing ? 0 : 1)
            VStack(spacing: Space.md) {
                Txt("YOUR SECRET", .label, color: Palette.goldDeep)
                Txt(word, .hero, align: .center)
                Txt(note, .small, color: Palette.muted, align: .center)
            }
            .padding(Space.lg)
            .frame(width: 260, height: 320)
            .background(Palette.card, in: shape)
            .overlay(shape.inset(by: 10).strokeBorder(Palette.gold.opacity(0.5), lineWidth: 1))
            .overlay(shape.strokeBorder(Palette.gold, lineWidth: 2))
            .rotation3DEffect(.degrees(180), axis: (x: 0, y: 1, z: 0))
            .opacity(showing ? 1 : 0)
            .accessibilityHidden(!showing)
        }
        .rotation3DEffect(.degrees(showing ? 180 : 0), axis: (x: 0, y: 1, z: 0))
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
