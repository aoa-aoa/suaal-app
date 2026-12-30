import SwiftUI

/// Two teams, act or draw. The words are only objects, places and everyday
/// moments, never a prophet or a Companion.
struct CharadesView: View {
    @Environment(Store.self) private var store

    private enum Stage { case setup, pass, peek, playing, result }

    @State private var stage: Stage = .setup
    @State private var drawing = false
    @State private var scores = [0, 0]
    @State private var team = 0
    @State private var round = 1
    @State private var deck: [String] = []
    @State private var lines: [[CGPoint]] = []
    @State private var gotIt = false

    private let rounds = 3
    private var words: [String] { drawing ? GameContent.draw : GameContent.act }
    private var word: String { deck.first ?? "" }

    var body: some View {
        Page(title: "Charades & Draw", camp: true) {
            switch stage {
            case .setup: setup
            case .pass: pass
            case .peek: peek
            case .playing: playing
            case .result: result
            }
        } footer: {
            footer
        }
        .animation(.spring(duration: 0.4), value: stage)
    }

    @ViewBuilder private var setup: some View {
        OptionRow(title: "Act it", subtitle: "Everyday moments, like looking for the moon", icon: "figure.walk", selected: !drawing) { drawing = false }
        OptionRow(title: "Draw it", subtitle: "Objects and places, like the Ark", icon: "pencil.tip", selected: drawing) { drawing = true }
    }

    /// Comes before every word, so the team that just played never sees it.
    @ViewBuilder private var pass: some View {
        scoreboard
        VStack(spacing: Space.md) {
            Txt("Round \(round) of \(rounds)", .label, color: Palette.goldDeep)
            LogoMark(height: 110)
            Txt("Pass the phone to Team \(team + 1)", .title, align: .center)
            Txt("Give it to your \(drawing ? "artist" : "actor"), and make sure nobody else can see.", .body, color: Palette.muted, align: .center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, Space.md)
    }

    @ViewBuilder private var peek: some View {
        scoreboard
        VStack(spacing: Space.md) {
            Txt("Round \(round) of \(rounds)", .label, color: Palette.goldDeep)
            Txt("Team \(team + 1), only the \(drawing ? "artist" : "actor") looks", .heading, align: .center)
            VStack(spacing: Space.sm) {
                Txt(drawing ? "DRAW" : "ACT", .label, color: Palette.gold)
                Txt(word, .hero, color: Palette.cream, align: .center)
            }
            .padding(Space.lg)
            .frame(maxWidth: .infinity, minHeight: 210)
            .background(Palette.green, in: RoundedRectangle(cornerRadius: Radius.lg, style: .continuous))
        }
        .frame(maxWidth: .infinity)
    }

    @ViewBuilder private var playing: some View {
        HStack(spacing: Space.md) {
            CountdownRing(seconds: 60) { finishTurn(false) }
            Txt(drawing ? "Draw! No letters or numbers." : "Act! No talking.", .heading)
        }
        if drawing {
            SketchPad(lines: $lines)
            AppButton("Clear", icon: "trash", tone: .light) { lines = [] }
        } else {
            SamiView(size: 200).frame(maxWidth: .infinity)
        }
    }

    @ViewBuilder private var result: some View {
        VStack(spacing: Space.sm) {
            SamiView(size: 170)
            Txt(resultLine, .hero, align: .center)
        }
        .frame(maxWidth: .infinity)
        scoreboard
    }

    private var resultLine: String {
        if scores[0] == scores[1] { return "It's a draw!" }
        return scores[0] > scores[1] ? "Team 1 wins!" : "Team 2 wins!"
    }

    private var scoreboard: some View {
        HStack(spacing: Space.sm) {
            WordTile(label: "TEAM 1", word: "\(scores[0])")
            WordTile(label: "TEAM 2", word: "\(scores[1])")
        }
    }

    @ViewBuilder private var footer: some View {
        switch stage {
        case .setup: AppButton("Start", icon: "play.fill", action: begin)
        case .pass: AppButton("Show the word") {
            store.played(word, from: words)
            stage = .peek
        }
        case .peek: AppButton("Hide it and start the clock") { stage = .playing }
        case .playing:
            AppButton("They got it!", icon: "checkmark") { finishTurn(true) }
            AppButton("Give up", tone: .light) { finishTurn(false) }
        case .result: AppButton("Play again", icon: "arrow.clockwise", action: begin)
        }
    }

    private func begin() {
        deck = store.wordDeck(words)
        scores = [0, 0]
        team = 0
        round = 1
        lines = []
        stage = .pass
    }

    private func finishTurn(_ correct: Bool) {
        guard stage == .playing else { return }
        if correct {
            scores[team] += 1
            Haptic.good()
        } else {
            Haptic.bad()
        }
        if !deck.isEmpty { deck.removeFirst() }
        lines = []
        if team == 1 { round += 1 }
        team = 1 - team
        if round > rounds {
            store.earn(10)
            stage = .result
        } else {
            stage = .pass
        }
    }
}

struct SketchPad: View {
    @Binding var lines: [[CGPoint]]
    @State private var current: [CGPoint] = []

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: Radius.lg, style: .continuous)
        Canvas { ctx, _ in
            for line in lines + [current] {
                guard let first = line.first else { continue }
                var path = Path()
                path.move(to: first)
                for point in line.dropFirst() { path.addLine(to: point) }
                if line.count == 1 { path.addLine(to: CGPoint(x: first.x + 0.5, y: first.y)) }
                ctx.stroke(path, with: .color(Palette.green), style: StrokeStyle(lineWidth: 6, lineCap: .round, lineJoin: .round))
            }
        }
        .frame(height: 340)
        .background(Palette.card, in: shape)
        .clipShape(shape)
        .overlay(shape.strokeBorder(Palette.gold, lineWidth: 2))
        .contentShape(Rectangle())
        .highPriorityGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { current.append($0.location) }
                .onEnded { _ in
                    lines.append(current)
                    current = []
                }
        )
        .accessibilityLabel("Drawing area")
    }
}
