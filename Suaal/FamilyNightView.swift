import SwiftUI

/// A whole evening, run for you: a story to hear, five questions to shout
/// out, one round of charades and something to talk about.
struct FamilyNightView: View {
    @Environment(Store.self) private var store
    @Environment(\.dismiss) private var dismiss
    @Environment(\.scenePhase) private var phase

    private enum Stage { case welcome, story, questions, charades, talk, end }

    private enum Turn { case choose, look, clock }

    private struct Step: Identifiable {
        let id: String
        let icon: String
        let minutes: String
    }

    private static let steps = [
        Step(id: "Hear a story together", icon: "play.fill", minutes: "5 min"),
        Step(id: "Five questions, everyone shouts", icon: "questionmark.bubble.fill", minutes: "4 min"),
        Step(id: "One round of charades", icon: "theatermasks.fill", minutes: "3 min"),
        Step(id: "One thing to talk about", icon: "bubble.left.and.bubble.right.fill", minutes: "3 min"),
    ]

    @State private var stage: Stage = .welcome
    @State private var chapter: Chapter = Library.chapters[0]
    @State private var questions: [Question] = []
    @State private var index = 0
    @State private var picked: Int?
    @State private var right = 0
    @State private var words: [String] = []
    @State private var guessed = 0
    @State private var turn: Turn = .choose
    @State private var showing = false      // the word is on screen

    var body: some View {
        ZStack {
            if stage == .story {
                ReaderView(
                    chapter: chapter, part: StoryPart(title: chapter.subtitle, paras: chapter.short),
                    line: "\(chapter.title), for Family Night", shortLine: chapter.title, startAt: 0, listen: true,
                    action: "On to the questions", onClose: { stage = .welcome }
                ) { _ in
                    store.heardTogether(chapter)
                    stage = .questions
                }
            } else {
                Page(title: "Family Night", camp: true) {
                    switch stage {
                    case .questions: quiz
                    case .charades: charades
                    case .talk: talk
                    case .end: ending
                    default: welcome
                    }
                } footer: {
                    footer
                }
            }
        }
        .animation(.easeInOut(duration: 0.35), value: stage)
        .onChange(of: phase) { _, now in
            // Nobody should see the word in the app switcher.
            guard now != .active else { return }
            showing = false
            if turn == .look { turn = .choose }
        }
        .onAppear { chapter = store.familyStory }
    }

    // MARK: Pages

    @ViewBuilder private var welcome: some View {
        Txt("Phones away, except this one. It runs the evening for you.", .heading)
        ForEach(Self.steps) { step in
            HStack(spacing: Space.sm) {
                IconBadge(icon: step.icon, size: 42)
                Txt(step.id, .bodyStrong)
                Spacer(minLength: 0)
                Txt(step.minutes, .small, color: Palette.goldDeep)
            }
        }
        Txt("Tonight's story", .heading)
        StoryWindow(art: Painting.name(for: chapter, lit: false), frame: World.of(chapter).frame, thickness: 7, sillHeight: 8, overhang: 4)
            .frame(height: 170)
            .padding(.horizontal, 6)
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Txt(chapter.title, .title)
                Txt(chapter.subtitle, .small, color: Palette.muted)
            }
            Spacer()
            Menu {
                ForEach(Library.units) { unit in
                    Menu(unit.title) {
                        ForEach(unit.chapters) { item in
                            Button { chapter = item } label: {
                                if store.data.familyStories?.contains(item.id) ?? false { Label("\(item.title), heard", systemImage: "checkmark") } else { Text(verbatim: item.title) }
                            }
                        }
                    }
                }
            } label: {
                Text(verbatim: "Change")
                    .font(TextStyle.bodyStrong.font)
                    .foregroundStyle(Palette.green)
                    .frame(minWidth: 80, minHeight: 44)
            }
        }
    }

    @ViewBuilder private var quiz: some View {
        if index < questions.count {
            Txt("Shout it out! Tap the answer most people said.", .heading)
            QuestionCard(question: questions[index], picked: picked) { pick in
                picked = pick
                if pick == questions[index].answer { right += 1 }
            }
            .id(index)
        }
    }

    @ViewBuilder private var charades: some View {
        switch turn {
        case .look:
            secret(rule: "Act it. No talking.")
        case .clock:
            HStack(spacing: Space.md) {
                CountdownRing(seconds: 60) { stage = .talk }
                Txt("\(guessed) guessed", .title)
            }
            if showing {
                secret(rule: "It hides itself in a moment.")
                    .task(id: words.first) {
                        try? await Task.sleep(for: .seconds(4))
                        if !Task.isCancelled { showing = false }
                    }
            } else {
                AppButton("Actor, show me the word", icon: "eye.fill", tone: .light) { showing = true }
                Txt("Everyone else, keep guessing.", .body, align: .center).frame(maxWidth: .infinity)
            }
        case .choose:
            LampWindow().frame(maxWidth: .infinity)
            Txt("Pick someone to act", .title, align: .center).frame(maxWidth: .infinity)
            Txt("How many can everyone guess in 60 seconds? No talking. Never act as a prophet or a Companion.", .body, align: .center).frame(maxWidth: .infinity)
        }
    }

    private func secret(rule: String) -> some View {
        SecretWindow(top: "Only the actor looks", word: words.first ?? "", rule: rule, paper: Color(hex: 0xFFF6E0), ink: Color(hex: 0x4A1A12))
            .frame(height: 380)
            .padding(.horizontal, -Space.xs)
    }

    @ViewBuilder private var talk: some View {
        Txt("Go round, one each", .title)
        ForEach(chapter.lessons, id: \.text) { lesson in
            CardBox(fill: Palette.card, border: Palette.gold) {
                Txt(lesson.text, .story)
                if let source = lesson.source { SourceLine(text: source) } else { Txt("A reflection from the Suaal team", .small, color: Palette.muted) }
            }
        }
        Txt("Which of these could we all do this week?", .heading)
    }

    @ViewBuilder private var ending: some View {
        VStack(spacing: Space.md) {
            LampWindow()
            Txt("What a night!", .hero, align: .center)
        }
        .frame(maxWidth: .infinity)
        HStack(spacing: Space.sm) {
            WordTile(label: "Questions", word: "\(right) of \(questions.count)")
            WordTile(label: "Charades", word: "\(guessed)")
        }
        if let dua = chapter.dua { DuaCard(dua: dua) }
    }

    // MARK: Footer

    @ViewBuilder private var footer: some View {
        switch stage {
        case .welcome, .story:
            AppButton("Begin", icon: "play.fill", action: begin)
        case .questions:
            AppButton(index + 1 < questions.count ? "Next question" : "On to charades", disabled: picked == nil) {
                if index + 1 < questions.count {
                    index += 1
                    picked = nil
                } else {
                    stage = .charades
                }
            }
        case .charades:
            switch turn {
            case .clock:
                AppButton("They got it! Next word", icon: "checkmark") {
                    guessed += 1
                    Haptic.good()
                    skip()
                }
                AppButton("Skip", tone: .light) { skip() }
            case .look:
                AppButton("Hide it and start the clock") {
                    showing = false
                    turn = .clock
                }
                AppButton("Different word", tone: .light) { skip() }
            case .choose:
                AppButton("I’m the actor, show me") {
                    store.played(words.first ?? "", from: GameContent.act)
                    turn = .look
                }
            }
        case .talk:
            AppButton("Finish") {
                store.earn(25)
                Haptic.good()
                stage = .end
            }
        case .end:
            AppButton("Done") { dismiss() }
        }
    }

    private func begin() {
        questions = Array(Library.questions(for: chapter, from: chapter.short).shuffled().prefix(5))
        words = store.wordDeck(GameContent.act)
        index = 0
        picked = nil
        right = 0
        guessed = 0
        turn = .choose
        showing = false
        stage = .story
    }

    private func skip() {
        if words.count > 1 { words.removeFirst() } else { words = store.wordDeck(GameContent.act) }
        store.played(words.first ?? "", from: GameContent.act)
        showing = turn == .clock
    }
}
