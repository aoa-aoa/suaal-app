import SwiftUI

/// The scene fills the whole screen. Small white boxes sit on top of it.
struct HomeView: View {
    @Environment(Store.self) private var store
    @State private var openChapter: Chapter?
    @State private var showSettings = false
    @State private var showBoard = false
    @State private var showDaily = false
    @State private var showRevisit = false
    @State private var showReminder = false
    @State private var offer: Offer?

    /// The sky follows the real time of day.
    private var sky: Double {
        switch Calendar.current.component(.hour, from: Date()) {
        case 5..<8: return 0.7
        case 8..<16: return 1.4
        case 16..<19: return 3
        default: return 0.05
        }
    }

    var body: some View {
        ZStack {
            SceneView(day: sky, shift: 0.1, horizon: 0.495, light: UnitPoint(x: 0.9, y: 0.7))
                .ignoresSafeArea()
            ScrollView {
                VStack(spacing: Space.sm) {
                    greeting
                    if let next = store.nextChapter { continueBox(next) }
                    WideBox(icon: "questionmark", title: "Question of the day", detail: store.dailyPick == nil ? "Tap to answer" : "Answered today", trailing: "") { showDaily = true }
                    WideBox(icon: "arrow.counterclockwise", title: "Revisit questions", detail: store.isFree ? "The ones you got wrong" : revisitLine, trailing: "", locked: store.isFree) {
                        if store.isFree { offer = Offer(id: "Go back over the questions you missed.") } else { showRevisit = true }
                    }
                    WideBox(icon: "trophy.fill", title: "Leaderboard", detail: "Worldwide and with friends", trailing: "\(store.data.points) pts", locked: store.isFree) {
                        if store.isFree { offer = Offer(id: "Join the leaderboard, and start leagues with friends.") } else { showBoard = true }
                    }
                    WideBox(icon: "bell.fill", title: "Reminder", detail: store.data.reminder.summary, trailing: "Change") { showReminder = true }
                }
                .padding(.horizontal, Space.lg)
                .padding(.bottom, Space.xl)
                .frame(maxWidth: maxContentWidth)
                .frame(maxWidth: .infinity)
            }
            .scrollIndicators(.hidden)
            .fadedEdges()
        }
        .fullScreenCover(item: $openChapter) { ChapterView(chapter: $0) }
        .fullScreenCover(isPresented: $showDaily) { DailyView() }
        .fullScreenCover(isPresented: $showRevisit) { RevisitView() }
        .sheet(isPresented: $showSettings) { SettingsView() }
        .sheet(isPresented: $showBoard) { LeaderboardView() }
        .sheet(isPresented: $showReminder) { ReminderView() }
        .offer($offer)
    }

    private var greeting: some View {
        VStack(spacing: Space.xs) {
            HStack {
                Button { showSettings = true } label: {
                    Image(systemName: "gearshape.fill")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundStyle(Palette.white)
                        .frame(width: 44, height: 44)
                }
                .accessibilityLabel("Settings")
                Spacer()
                Label("\(store.streak) day streak", systemImage: "flame.fill")
                    .font(TextStyle.small.font)
                    .foregroundStyle(Palette.goldSoft)
            }
            Txt("As-salamu 'alaykum", .title, color: Palette.goldSoft, align: .center)
            Text(verbatim: store.data.name.isEmpty ? (store.data.points == 0 ? "Welcome" : "Welcome back") : store.data.name)
                .font(.custom(FontName.serifBold, size: 56, relativeTo: .largeTitle))
                .minimumScaleFactor(0.5)
                .lineLimit(1)
                .foregroundStyle(Palette.white)
            Txt(Date().formatted(.dateTime.weekday(.wide).day().month(.wide)), .body, color: Palette.white, align: .center)
        }
        .shadow(color: Palette.night.opacity(0.5), radius: 8)
        .frame(maxWidth: .infinity)
        .padding(.bottom, 170)
    }

    private var revisitLine: String {
        let count = store.data.toRevisit.count
        if count == 0 { return "Nothing to redo" }
        return count == 1 ? "You have 1 to redo" : "You have \(count) to redo"
    }

    private func continueBox(_ chapter: Chapter) -> some View {
        let look = UnitLook.of(chapter)
        let locked = !store.canOpen(chapter)
        return Button {
            if locked { offer = Offer(id: "Continue your path with \(chapter.title).") } else { openChapter = chapter }
        } label: {
            HStack(spacing: Space.md) {
                IconBadge(icon: chapter.icon, size: 56, fill: look.fill, tint: look.accent)
                VStack(alignment: .leading, spacing: 2) {
                    Txt("Continue your path", .small, color: Palette.goldDeep)
                    Txt(chapter.title, .question)
                }
                Spacer(minLength: 0)
                Image(systemName: locked ? "lock.fill" : "chevron.right").font(.system(size: 16, weight: .bold)).foregroundStyle(Palette.gold)
            }
            .padding(Space.md)
            .background(Palette.card, in: RoundedRectangle(cornerRadius: Radius.lg, style: .continuous))
        }
        .buttonStyle(PressStyle())
    }
}

/// Full-width white box, one line high.
struct WideBox: View {
    let icon: String
    let title: String
    let detail: String
    let trailing: String
    var locked: Bool = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Space.sm) {
                IconBadge(icon: icon, size: 42)
                VStack(alignment: .leading, spacing: 2) {
                    Txt(title, .bodyStrong)
                    Txt(detail, .small, color: Palette.muted)
                }
                Spacer(minLength: 0)
                if locked {
                    Image(systemName: "lock.fill").font(.system(size: 15, weight: .bold)).foregroundStyle(Palette.gold)
                } else if trailing.isEmpty {
                    Image(systemName: "chevron.right").font(.system(size: 14, weight: .bold)).foregroundStyle(Palette.gold)
                } else {
                    Txt(trailing, .small, color: Palette.goldDeep)
                }
            }
            .padding(Space.md)
            .background(Palette.card, in: RoundedRectangle(cornerRadius: Radius.lg, style: .continuous))
        }
        .buttonStyle(PressStyle())
    }
}

// MARK: - Question of the day

struct DailyView: View {
    @Environment(Store.self) private var store
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        Page(title: "Question of the day") {
            QuestionCard(question: store.dailyQuestion, picked: store.dailyPick) { store.answerDaily($0) }
        } footer: {
            AppButton(store.dailyPick == nil ? "Pick an answer" : "Done", disabled: store.dailyPick == nil) { dismiss() }
        }
    }
}

// MARK: - Revisit

struct RevisitView: View {
    @Environment(Store.self) private var store
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        let queue = store.data.toRevisit.compactMap { Library.question($0) }
        QuizView(title: "Revisit questions", questions: queue) { dismiss() }
    }
}

/// Runs through some questions one at a time. Used for questions to revisit and
/// at the end of a chapter. Ends with how many they got right.
struct QuizView: View {
    let title: String
    let onFinish: () -> Void
    @Environment(Store.self) private var store
    @State private var questions: [Question]
    @State private var index = 0
    @State private var picked: Int?
    @State private var right = 0
    @State private var finished = false

    init(title: String, questions: [Question], onFinish: @escaping () -> Void) {
        self.title = title
        self.onFinish = onFinish
        _questions = State(initialValue: questions)
    }

    var body: some View {
        Page(title: title) {
            if finished {
                score
            } else if index < questions.count {
                ProgressBar(value: Double(index + 1) / Double(questions.count))
                QuestionCard(question: questions[index], picked: picked) { pick in
                    let correct = pick == questions[index].answer
                    picked = pick
                    if correct { right += 1 }
                    store.record(questions[index], correct: correct)
                }
                .id(index)
            } else {
                Txt("Nothing to redo right now. Any question you get wrong will wait for you here.", .body, color: Palette.muted)
            }
        } footer: {
            AppButton(finished ? "Continue" : (index + 1 < questions.count ? "Next" : "Finish"), disabled: !finished && picked == nil && !questions.isEmpty) {
                if finished || questions.isEmpty {
                    onFinish()
                } else if index + 1 < questions.count {
                    withAnimation(.spring(duration: 0.4)) {
                        index += 1
                        picked = nil
                    }
                } else {
                    withAnimation(.spring(duration: 0.4)) { finished = true }
                    Haptic.good()
                }
            }
        }
    }

    private var score: some View {
        VStack(spacing: Space.md) {
            SamiView(size: 170)
            Txt("You got \(right) of \(questions.count)", .hero, align: .center)
            Txt(scoreLine, .body, color: Palette.muted, align: .center)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, Space.xl)
    }

    private var scoreLine: String {
        let missed = questions.count - right
        if missed == 0 { return "Every one of them. Well done!" }
        if store.isFree { return missed == 1 ? "You missed 1. You can read the story again at any time." : "You missed \(missed). You can read the story again at any time." }
        return missed == 1 ? "The one you missed is waiting in Revisit questions." : "The \(missed) you missed are waiting in Revisit questions."
    }
}
