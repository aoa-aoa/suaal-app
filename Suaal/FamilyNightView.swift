import SwiftUI

/// A whole evening, run for you: a story to watch, five questions to shout
/// out, one round of charades and something to talk about.
struct FamilyNightView: View {
    @Environment(Store.self) private var store
    @Environment(\.dismiss) private var dismiss

    private enum Stage { case welcome, story, questions, charades, talk, end }

    private struct Step: Identifiable {
        let id: String
        let icon: String
        let minutes: String
    }

    private static let steps = [
        Step(id: "Watch a story together", icon: "play.rectangle.fill", minutes: "5 min"),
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
    @State private var acting = false

    var body: some View {
        ZStack {
            if stage == .story {
                CinemaView(chapter: chapter, ending: "On to the questions") { stage = .questions }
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
        .onAppear { chapter = store.nextChapter ?? Library.chapters[0] }
    }

    // MARK: Pages

    @ViewBuilder private var welcome: some View {
        SamiSays("Phones away, except this one. I'll run the evening.")
        ForEach(Self.steps) { step in
            HStack(spacing: Space.sm) {
                IconBadge(icon: step.icon, size: 42)
                Txt(step.id, .bodyStrong)
                Spacer(minLength: 0)
                Txt(step.minutes, .small, color: Palette.goldDeep)
            }
        }
        Txt("Tonight's story", .heading)
        TokenScene(chapter: chapter)
            .frame(height: 180)
            .clipShape(RoundedRectangle(cornerRadius: Radius.md, style: .continuous))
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
                            Button(item.title) { chapter = item }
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
        if acting {
            HStack(spacing: Space.md) {
                CountdownRing(seconds: 60) { stage = .talk }
                Txt("\(guessed) guessed", .title)
            }
            Txt("Only the actor looks at this", .small, color: Palette.muted)
            VStack(spacing: Space.sm) {
                Txt("ACT", .label, color: Palette.gold)
                Txt(words.first ?? "", .hero, color: Palette.cream, align: .center)
            }
            .padding(Space.lg)
            .frame(maxWidth: .infinity, minHeight: 210)
            .background(Palette.green, in: RoundedRectangle(cornerRadius: Radius.lg, style: .continuous))
        } else {
            SamiView(size: 150).frame(maxWidth: .infinity)
            Txt("Pick someone to act", .title, align: .center).frame(maxWidth: .infinity)
            Txt("How many can everyone guess in 60 seconds? No talking. Never act as a prophet or a Companion.", .body, align: .center).frame(maxWidth: .infinity)
        }
    }

    @ViewBuilder private var talk: some View {
        Txt("Go round, one each", .title)
        ForEach(chapter.lessons, id: \.text) { lesson in
            CardBox(fill: Palette.card, border: Palette.gold) {
                Txt(lesson.text, .story)
                if let source = lesson.source { SourceLine(text: source) }
            }
        }
        SamiSays("Which of these could we all do this week?")
    }

    @ViewBuilder private var ending: some View {
        VStack(spacing: Space.md) {
            SamiView(size: 170)
            Txt("What a night!", .hero, align: .center)
        }
        .frame(maxWidth: .infinity)
        HStack(spacing: Space.sm) {
            WordTile(label: "QUESTIONS", word: "\(right) of \(questions.count)")
            WordTile(label: "CHARADES", word: "\(guessed)")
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
            if acting {
                AppButton("Got it! Next word", icon: "checkmark") {
                    guessed += 1
                    Haptic.good()
                    skip()
                }
                AppButton("Skip", tone: .light) { skip() }
            } else {
                AppButton("Start the clock") {
                    store.played(words.first ?? "", from: GameContent.act)
                    acting = true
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
        questions = Array(Library.questions(for: chapter).shuffled().prefix(5))
        words = store.wordDeck(GameContent.act)
        index = 0
        picked = nil
        right = 0
        guessed = 0
        acting = false
        stage = .story
    }

    private func skip() {
        if words.count > 1 { words.removeFirst() } else { words = store.wordDeck(GameContent.act) }
        store.played(words.first ?? "", from: GameContent.act)
    }
}
