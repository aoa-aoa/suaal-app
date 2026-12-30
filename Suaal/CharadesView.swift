import SwiftUI

/// Two teams, act or draw. The words are only objects, places and everyday
/// moments, never a prophet or a Companion. The word is only ever on screen
/// after someone says they're the one who should see it.
struct CharadesView: View {
    @Environment(Store.self) private var store
    @Environment(\.dismiss) private var dismiss
    @Environment(\.scenePhase) private var phase
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private enum Stage { case setup, pass, secret, playing, paused, result }

    @State private var stage: Stage = .setup
    @State private var drawing = false
    @State private var scores = [0, 0]
    @State private var team = 0
    @State private var round = 1
    @State private var deck: [String] = []
    @State private var lines: [[CGPoint]] = []
    @State private var last: String?            // how the turn before went
    @State private var left: Double = 60
    @State private var reminding = false        // the word is back on screen while paused
    @State private var leaving = false

    private static let turn: Double = 60
    private let rounds = 3
    private var words: [String] { drawing ? GameContent.draw : GameContent.act }
    private var word: String { deck.first ?? "" }
    private var player: String { drawing ? "artist" : "actor" }
    private var rule: String { drawing ? "Draw it. No letters or numbers." : "Act it. No talking." }

    private let brown = Color(hex: 0x4A1A12)
    private let paper = Color(hex: 0xFFF6E0)

    var body: some View {
        VStack(spacing: 0) {
            header
            Group {
                switch stage {
                case .setup: setup
                case .pass: pass
                case .secret: secret
                case .playing: playing
                case .paused: paused
                case .result: result
                }
            }
            .frame(maxWidth: maxContentWidth, maxHeight: .infinity)
        }
        .foregroundStyle(stage == .playing ? brown : Lamp.cream)
        .background((stage == .playing ? Lamp.glow : World.house.wall).ignoresSafeArea())
        .preferredColorScheme(stage == .playing ? .light : .dark)
        .keepsAwake(stage == .secret || stage == .playing)
        .task(id: stage) { await run() }
        .onChange(of: phase) { _, now in
            // Nobody should see the word in the app switcher, or lose time to a call.
            guard now != .active else { return }
            reminding = false
            if stage == .secret { stage = .pass }
            if stage == .playing { stage = .paused }
        }
        .confirmationDialog("End this game?", isPresented: $leaving, titleVisibility: .visible) {
            Button("End the game", role: .destructive) { dismiss() }
            Button("Keep playing", role: .cancel) {}
        }
    }

    private var header: some View {
        HStack {
            Button {
                if stage == .setup || stage == .result { dismiss() } else {
                    if stage == .playing { stage = .paused }
                    if stage == .secret { stage = .pass }
                    leaving = true
                }
            } label: {
                Image(systemName: "xmark").iconSize(.title3).frame(minWidth: 44, minHeight: 44).contentShape(Rectangle())
            }
            .accessibilityLabel("End the game")
            Spacer()
            Text(verbatim: stage == .setup || stage == .result ? "Charades & Draw" : "Team \(team + 1), round \(round) of \(rounds)")
                .font(.system(.body, weight: .semibold))
        }
        .padding(.leading, 14)
        .padding(.trailing, 24)
        .padding(.top, 4)
    }

    // MARK: Before a turn

    private var setup: some View {
        Screen {
            displayText("Act it or draw it?", size: 38).multilineTextAlignment(.center)
            Text(verbatim: "Two teams, three rounds, one minute each.").font(.system(.body)).multilineTextAlignment(.center)
            choice("Act it", "Everyday moments, like looking for the moon", !drawing) { drawing = false }
            choice("Draw it", "Objects and places, like the Ark", drawing) { drawing = true }
        } buttons: {
            WallButton("Start", main: true, action: begin)
        }
    }

    private func choice(_ title: String, _ detail: String, _ on: Bool, _ action: @escaping () -> Void) -> some View {
        let shape = RoundedRectangle(cornerRadius: 16, style: .continuous)
        return Button {
            Haptic.tap()
            action()
        } label: {
            HStack(spacing: 14) {
                Circle().strokeBorder(on ? Lamp.glow : Lamp.cream.opacity(0.7), lineWidth: on ? 7 : 2).frame(width: 24, height: 24)
                VStack(alignment: .leading, spacing: 1) {
                    Text(verbatim: title).font(.system(.body, weight: .semibold))
                    Text(verbatim: detail).font(.system(.subheadline))
                }
                .multilineTextAlignment(.leading)
                Spacer(minLength: 0)
            }
            .padding(16)
            .background(World.house.frame, in: shape)
            .overlay(shape.strokeBorder(on ? Lamp.glow : .clear, lineWidth: 3))
        }
        .buttonStyle(PressStyle())
        .accessibilityAddTraits(on ? .isSelected : [])
    }

    /// Comes before every word, so the team that just played never sees it.
    private var pass: some View {
        Screen {
            if let last {
                Text(verbatim: last).font(.system(.body, weight: .semibold)).multilineTextAlignment(.center)
            }
            scoreboard
            displayText("Pass the phone to Team \(team + 1)", size: 40).multilineTextAlignment(.center).fixedSize(horizontal: false, vertical: true)
            Text(verbatim: "Choose your \(player). Everyone else, look away.").font(.system(.title3)).multilineTextAlignment(.center)
        } buttons: {
            WallButton("I’m the \(player), show me", main: true) {
                store.played(word, from: words)
                stage = .secret
            }
        }
    }

    private var secret: some View {
        VStack(spacing: 0) {
            SecretWindow(top: "Only the \(player) looks", word: word, rule: rule, paper: paper, ink: brown)
            VStack(spacing: 6) {
                WallButton("Hide it and start the clock", main: true) {
                    left = Self.turn
                    lines = []
                    stage = .playing
                }
                Button {
                    deck.append(deck.removeFirst())
                    store.played(word, from: words)
                } label: {
                    Text(verbatim: "Different prompt").font(.system(.body, weight: .semibold)).frame(maxWidth: .infinity, minHeight: 48).contentShape(Rectangle())
                }
            }
            .padding(.horizontal, 24)
            .padding(.vertical, Space.sm)
        }
    }

    // MARK: The clock

    private var playing: some View {
        VStack(spacing: 14) {
            if drawing {
                HStack(spacing: 14) {
                    digits(72)
                    Text(verbatim: "Draw. No letters or numbers.").font(.system(.body, weight: .semibold))
                    Spacer(minLength: 0)
                    Button { lines = [] } label: { Image(systemName: "trash").iconSize(.title3).frame(minWidth: 48, minHeight: 48) }
                        .accessibilityLabel("Clear the drawing")
                }
                SketchPad(lines: $lines).frame(maxHeight: .infinity)
            } else {
                Spacer(minLength: 0)
                digits(230)
                Text(verbatim: "Act. No talking.").font(.system(.title2, weight: .semibold))
                Spacer(minLength: 0)
            }
            Button { finishTurn(true) } label: {
                Text(verbatim: "They got it")
                    .font(.system(.title, weight: .bold))
                    .foregroundStyle(paper)
                    .frame(maxWidth: .infinity, minHeight: drawing ? 76 : 108)
                    .background(World.house.frame, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
            }
            .buttonStyle(PressStyle())
            Button { stage = .paused } label: {
                Text(verbatim: "Pause")
                    .font(.system(.body, weight: .semibold))
                    .frame(maxWidth: .infinity, minHeight: 56)
                    .background(brown.opacity(0.12), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            }
            .buttonStyle(PressStyle())
        }
        .padding(.horizontal, 24)
        .padding(.vertical, Space.sm)
    }

    /// Each digit has its own fixed space, so the number never shuffles about.
    private func digits(_ size: CGFloat) -> some View {
        let shown = Array(String(Int(left.rounded(.up))))
        return HStack(spacing: 0) {
            ForEach(shown.indices, id: \.self) { index in
                Text(verbatim: String(shown[index]))
                    .font(.custom(FontName.display, fixedSize: size))
                    .frame(width: size * 0.56)
            }
        }
        .lineLimit(1)
        .minimumScaleFactor(0.5)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(Int(left.rounded(.up))) seconds left")
        .accessibilityAddTraits(.updatesFrequently)
    }

    private var paused: some View {
        VStack(spacing: 0) {
            if reminding {
                SecretWindow(top: "Only the \(player) looks", word: word, rule: "It hides itself in a moment.", paper: paper, ink: brown)
                    .task {
                        try? await Task.sleep(for: .seconds(5))
                        if !Task.isCancelled { reminding = false }
                    }
                WallButton("Hide it now", main: true) { reminding = false }
                    .padding(.horizontal, 24)
                    .padding(.vertical, Space.sm)
            } else {
                Screen {
                    displayText("Paused", size: 48)
                    Text(verbatim: "\(Int(left.rounded(.up))) seconds left").font(.system(.title3))
                } buttons: {
                    WallButton("Carry on", icon: "play.fill", main: true) { stage = .playing }
                    WallButton("Forgotten it? Show the \(player)") { reminding = true }
                    WallButton("End this turn") { finishTurn(false) }
                }
            }
        }
    }

    /// Counts by the real time, so a slow moment can't stretch a turn.
    private func run() async {
        guard stage == .playing else { return }
        let end = Date().addingTimeInterval(left)
        while !Task.isCancelled {
            left = max(0, end.timeIntervalSinceNow)
            if left <= 0 { return finishTurn(false) }
            try? await Task.sleep(for: .milliseconds(200))
        }
    }

    // MARK: Scores

    private var scoreboard: some View {
        HStack(spacing: 12) {
            ForEach(0..<2, id: \.self) { index in
                VStack(spacing: 0) {
                    Text(verbatim: "Team \(index + 1)").font(.system(.subheadline, weight: .semibold))
                    displayText("\(scores[index])", size: 40)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background(World.house.frame, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                .accessibilityElement(children: .combine)
            }
        }
    }

    private var result: some View {
        Screen {
            if let last { Text(verbatim: last).font(.system(.body, weight: .semibold)).multilineTextAlignment(.center) }
            displayText(scores[0] == scores[1] ? "It’s a draw" : (scores[0] > scores[1] ? "Team 1 wins" : "Team 2 wins"), size: 48).multilineTextAlignment(.center)
            scoreboard
        } buttons: {
            WallButton("Play again", main: true, action: begin)
            WallButton("Done") { dismiss() }
        }
    }

    private func begin() {
        deck = store.wordDeck(words)
        scores = [0, 0]
        team = 0
        round = 1
        lines = []
        last = nil
        stage = .pass
    }

    private func finishTurn(_ correct: Bool) {
        guard stage == .playing || stage == .paused else { return }
        last = correct ? "Team \(team + 1) got it: \(word)" : "It was: \(word)"
        if correct {
            scores[team] += 1
            Haptic.good()
        } else {
            Haptic.bad()
        }
        if !deck.isEmpty { deck.removeFirst() }
        reminding = false
        if team == 1 { round += 1 }
        team = 1 - team
        if round > rounds {
            round = rounds
            store.earn(10)
            stage = .result
        } else {
            stage = .pass
        }
    }

    /// Words in the middle, buttons at the bottom, and room for large text.
    private struct Screen<Words: View, Buttons: View>: View {
        @ViewBuilder var words: () -> Words
        @ViewBuilder var buttons: () -> Buttons

        var body: some View {
            VStack(spacing: 0) {
                GeometryReader { geo in
                    ScrollView {
                        VStack(spacing: 20) { words() }
                            .padding(.horizontal, 24)
                            .padding(.vertical, Space.md)
                            .frame(maxWidth: .infinity, minHeight: geo.size.height)
                    }
                    .scrollBounceBehavior(.basedOnSize)
                }
                VStack(spacing: 10) { buttons() }
                    .padding(.horizontal, 24)
                    .padding(.vertical, Space.sm)
            }
        }
    }
}

/// A word on paper in an arch. The type steps down until a long one fits.
struct SecretWindow: View {
    let top: String
    let word: String
    let rule: String
    let paper: Color
    let ink: Color

    var body: some View {
        VStack(spacing: 0) {
            VStack(spacing: 18) {
                Spacer(minLength: 60)
                Text(verbatim: top).font(.system(.body, weight: .semibold))
                ViewThatFits(in: .vertical) {
                    ForEach([64, 52, 42, 32, 24] as [CGFloat], id: \.self) { size in
                        Text(verbatim: word).font(.custom(FontName.display, fixedSize: size)).fixedSize(horizontal: false, vertical: true)
                    }
                }
                Text(verbatim: rule).font(.system(.body))
                Spacer(minLength: 20)
            }
            .multilineTextAlignment(.center)
            .foregroundStyle(ink)
            .padding(.horizontal, 26)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(paper, in: WindowShape())
            RoundedRectangle(cornerRadius: 3).fill(Lamp.glow).frame(height: 12).padding(.horizontal, -12)
        }
        .padding(.horizontal, 24)
        .padding(.top, Space.sm)
        // Never read out just by landing on it, as the whole room could hear.
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(top). The word is on the screen.")
        .accessibilityHint("Double tap to hear it. Use headphones if the others are near.")
        .accessibilityAddTraits(.isButton)
        .accessibilityAction { AccessibilityNotification.Announcement("\(word). \(rule)").post() }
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
                ctx.stroke(path, with: .color(Color(hex: 0x4A1A12)), style: StrokeStyle(lineWidth: 6, lineCap: .round, lineJoin: .round))
            }
        }
        .background(Color(hex: 0xFFF6E0), in: shape)
        .clipShape(shape)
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
