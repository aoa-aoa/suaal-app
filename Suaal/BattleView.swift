import SwiftUI

/// What an online battle would feel like. The opponent is a demo that runs on
/// the phone, and the screen says so. Real matches need accounts and a server.
/// Each right answer lights a window. Most windows wins, and points for speed
/// only settle a draw.
struct BattleView: View {
    @Environment(Store.self) private var store
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.accessibilityVoiceOverEnabled) private var voiceOver
    @Environment(\.dynamicTypeSize) private var typeSize
    private enum Stage { case lobby, searching, playing, result }

    private struct Side {
        var windows = 0
        var points = 0
    }

    @State private var stage: Stage = .lobby
    @State private var questions: [Question] = []
    @State private var index = 0
    @State private var picked: Int?             // -1 when the time ran out
    @State private var gained = 0
    @State private var asked = Date()
    @State private var me = Side()
    @State private var demo = Side()
    @State private var missed = 0
    @State private var search: Task<Void, Never>?
    @AccessibilityFocusState private var onAnswer: Bool

    /// Longer for anyone reading very large text or listening to the question.
    private var seconds: Int { typeSize.isAccessibilitySize || voiceOver ? 45 : 15 }

    /// Their painting shows the answer, so it stays hidden until they've answered.
    private static let givenAway: Set<String> = [
        "nuh1", "ibrahim1", "isa3", "revelation1", "hijrah6", "badr7", "trench1", "trench2", "yusuf2", "yusuf3", "yunus1",
    ]

    var body: some View {
        Group {
            switch stage {
            case .lobby: lobby
            case .searching: searching
            case .playing: if index < questions.count { playing(questions[index]) }
            case .result: result
            }
        }
        .onDisappear { search?.cancel() }
    }

    // MARK: Before and after

    private var lobby: some View {
        GameScreen(title: "Battle", world: .dusk, centred: true) {
            HStack(spacing: 14) {
                ForEach(0..<5, id: \.self) { window in
                    MiniWindow().fill(window < 3 ? Lamp.glow : Color.white.opacity(0.22)).frame(width: 40, height: 50)
                }
            }
            .accessibilityHidden(true)
            displayText("Light the most windows", size: 40).fixedSize(horizontal: false, vertical: true).accessibilityAddTraits(.isHeader)
            Text(verbatim: "Five questions. Each right answer lights a window. If it’s a draw, the faster answers win.")
                .font(.system(.title3))
                .fixedSize(horizontal: false, vertical: true)
            Text(verbatim: "This is a demo. You’ll play a computer opponent for now.")
                .font(.system(.body))
                .fixedSize(horizontal: false, vertical: true)
                .padding(16)
                .frame(maxWidth: .infinity)
                .background(World.dusk.frame, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        } buttons: {
            WallButton("Find an opponent", main: true, action: find)
        }
    }

    private var searching: some View {
        GameScreen(title: "Battle", world: .dusk, centred: true) {
            ProgressView().tint(Lamp.glow).controlSize(.large)
            displayText("Finding an opponent", size: 36)
        } buttons: {
            WallButton("Cancel") {
                search?.cancel()
                stage = .lobby
            }
        }
    }

    private var result: some View {
        GameScreen(title: "Battle", world: .dusk, centred: true) {
            displayText(resultLine, size: 52).fixedSize(horizontal: false, vertical: true).accessibilityAddTraits(.isHeader)
            if me.windows == demo.windows && me.points != demo.points {
                Text(verbatim: "The same number of windows, so the faster answers won.").font(.system(.body)).fixedSize(horizontal: false, vertical: true)
            }
            VStack(spacing: 12) {
                total("You", me, Lamp.glow)
                total("Demo", demo, Lamp.cream)
            }
            if missed > 0 {
                Text(verbatim: missed == 1 ? "The one you missed is waiting on the home page." : "The \(missed) you missed are waiting on the home page.")
                    .font(.system(.body))
                    .fixedSize(horizontal: false, vertical: true)
            }
        } buttons: {
            WallButton("Rematch", main: true, action: find)
        }
    }

    private var ahead: Int {
        let gap = me.windows == demo.windows ? me.points - demo.points : me.windows - demo.windows
        return gap.signum()
    }

    private var resultLine: String { ahead == 0 ? "A draw!" : (ahead > 0 ? "You won!" : (demo.windows - me.windows <= 1 ? "So close!" : "Demo won")) }

    private func total(_ name: String, _ side: Side, _ color: Color) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(verbatim: name)
                Spacer()
                Text(verbatim: "\(side.points) points")
            }
            .font(.system(.body, weight: .semibold))
            windows(side.windows, color, 32)
        }
        .padding(18)
        .background(World.dusk.frame, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(name): \(side.windows) of 5 windows, \(side.points) points")
    }

    private func windows(_ lit: Int, _ color: Color, _ width: CGFloat) -> some View {
        HStack(spacing: width * 0.36) {
            ForEach(0..<5, id: \.self) { window in
                MiniWindow().fill(window < lit ? color : Color.white.opacity(0.2)).frame(width: width, height: width * 1.25)
            }
        }
    }

    // MARK: A question

    private func playing(_ question: Question) -> some View {
        let hidden = picked == nil && (question.about == nil || Self.givenAway.contains(question.id))
        let world = picked == nil && question.about == nil ? World.plain : World.of(id: question.chapter)
        let art = hidden ? (question.about == nil ? "glass-suaal" : "glass-\(question.chapter)") : Library.chapter(question.chapter).flatMap { Painting.name(for: $0, lit: false) }
        return GeometryReader { geo in
            // Smaller on a short phone once the answer is up, so the question stays in view.
            let height = min(geo.size.height * (picked != nil && geo.size.height < 720 ? 0.17 : 0.25), 230)
            VStack(spacing: 0) {
                GameScreen(title: "Battle", world: world, progress: Double(index + 1) / Double(questions.count), asks: true) {
                    if !typeSize.isAccessibilitySize {
                        StoryWindow(art: art, frame: world.frame)
                            .frame(width: height * 0.92, height: height)
                            .frame(maxWidth: .infinity)
                    }
                    HStack(spacing: 20) {
                        score("You", me, Lamp.glow)
                        score("Demo", demo, Lamp.cream)
                    }
                    .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                    Text(verbatim: question.text.glued)
                        .font(.system(.title2, design: .serif, weight: .semibold))
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityAddTraits(.isHeader)
                    if picked == nil {
                        VStack(spacing: 10) {
                            ForEach(Array(question.options.enumerated()), id: \.offset) { place, option in
                                Button { answer(place) } label: {
                                    Text(verbatim: option.glued)
                                        .font(.system(.body, weight: .semibold))
                                        .multilineTextAlignment(.leading)
                                        .fixedSize(horizontal: false, vertical: true)
                                        .foregroundStyle(world.paper().ink)
                                        .padding(.horizontal, 18)
                                        .padding(.vertical, 10)
                                        .frame(maxWidth: .infinity, minHeight: 58, alignment: .leading)
                                        .background(Lamp.cream, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                                }
                                .buttonStyle(PressStyle())
                            }
                        }
                    }
                } buttons: {
                    if picked == nil { timer }
                }
                .id(index)
                if picked != nil {
                    ViewThatFits(in: .vertical) {
                        answerPanel(question, world)
                        ScrollView { answerPanel(question, world) }
                    }
                    .frame(maxWidth: .infinity)
                    .background(Lamp.cream.ignoresSafeArea())
                    .layoutPriority(1)
                    .transition(.move(edge: .bottom))
                }
            }
        }
        .background(world.wall.ignoresSafeArea())
        .animation(reduceMotion ? nil : .easeOut(duration: 0.28), value: picked)
    }

    private var timer: some View {
        GameClock(seconds: seconds, onEnd: { answer(-1) }) { left in
            HStack(spacing: 10) {
                ProgressTrack(part: Double(left) / Double(seconds))
                Text(verbatim: "\(left) sec").font(.system(.body, weight: .semibold)).fixedSize().frame(minWidth: 60, alignment: .trailing)
            }
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        }
        .id(index)
    }

    private func score(_ name: String, _ side: Side, _ color: Color) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack {
                Text(verbatim: name)
                Spacer(minLength: 0)
                Text(verbatim: "\(side.points)").monospacedDigit()
            }
            .font(.system(.callout, weight: .semibold))
            windows(side.windows, color, 20)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(name): \(side.windows) windows, \(side.points) points")
    }

    private func answerPanel(_ question: Question, _ world: World) -> some View {
        let paper = world.paper()
        let right = picked == question.answer
        return VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .firstTextBaseline) {
                displayText(right ? "Correct" : (picked == -1 ? "Time’s up" : "Not this time"), size: 30, relativeTo: .title)
                Spacer(minLength: 0)
                if right { displayText("+\(gained)", size: 30, relativeTo: .title) }
            }
            if !right { Text(verbatim: "The answer is").font(.system(.subheadline, weight: .semibold)).accessibilityHidden(true) }
            Text(verbatim: question.options[question.answer].glued)
                .font(.system(.title3, weight: .semibold))
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityLabel("The answer is \(question.options[question.answer])")
            Text(verbatim: question.why.glued)
                .font(.system(.body, design: .serif))
                .fixedSize(horizontal: false, vertical: true)
            SourceLine(text: question.source, color: paper.link)
            PageButton(index + 1 < questions.count ? "Next question" : "See who won", paper: paper, action: advance)
        }
        .foregroundStyle(paper.ink)
        .padding(.horizontal, 24)
        .padding(.top, 20)
        .padding(.bottom, Space.sm)
        .frame(maxWidth: maxContentWidth, alignment: .leading)
        .accessibilityElement(children: .contain)
        .accessibilityFocused($onAnswer)
    }

    // MARK: Playing

    private func find() {
        stage = .searching
        search = Task {
            try? await Task.sleep(for: .seconds(2))
            if Task.isCancelled { return }
            start()
        }
    }

    /// Questions from chapters you've finished come first.
    private func start() {
        let known = Library.questions.filter { q in store.data.done.contains(q.chapter) }.shuffled()
        let others = Library.questions.filter { !known.contains($0) }.shuffled()
        questions = Array((known + others).prefix(5)).shuffled()
        index = 0
        picked = nil
        me = Side()
        demo = Side()
        missed = 0
        asked = Date()
        stage = .playing
    }

    private func answer(_ pick: Int) {
        guard picked == nil, index < questions.count else { return }
        let question = questions[index]
        let right = pick == question.answer
        gained = right ? max(40, 100 - Int(Date().timeIntervalSince(asked) * 60 / Double(seconds))) : 0
        picked = pick
        if right {
            me.windows += 1
            me.points += gained
            Haptic.good()
        } else {
            missed += 1
            Haptic.bad()
        }
        if Int.random(in: 0..<10) < 6 {
            demo.windows += 1
            demo.points += Int.random(in: 50...90)
        }
        store.record(question, correct: right)
        Task {
            try? await Task.sleep(for: .milliseconds(350))
            onAnswer = true
        }
    }

    private func advance() {
        if index + 1 < questions.count {
            index += 1
            picked = nil
            asked = Date()
        } else {
            store.earn(ahead >= 0 ? 15 : 8)
            stage = .result
        }
    }
}
