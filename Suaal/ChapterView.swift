import SwiftUI

/// One story. The short version is a single page. The full story is a book of
/// many chapters, read in any order and at any pace.
struct ChapterView: View {
    let chapter: Chapter
    @Environment(Store.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var stage: Stage = .cover
    @State private var full: Bool?
    @State private var wasNew = false
    @State private var watching = false
    @State private var telling = false
    @State private var offer: Offer?

    private enum Stage: Equatable { case cover, part(Int), lessons, quiz, token }

    private var showFull: Bool { full ?? (store.data.depth > 0) }
    private var readCount: Int { chapter.parts.indices.filter { store.hasRead($0, of: chapter) }.count }
    private var nextPart: Int? { chapter.parts.indices.first { !store.hasRead($0, of: chapter) } }

    private var quizQuestions: [Question] {
        let all = Library.questions(for: chapter)
        return showFull ? all : Array(all.enumerated().filter { $0.offset % 2 == 0 }.map(\.element))
    }

    var body: some View {
        ZStack {
            switch stage {
            case .cover:
                if showFull { contents } else { shortPage }
            case .part(let index):
                PartView(chapter: chapter, index: index, onBack: { stage = .cover }) { finishedPart(index) }
                    .id(index)
            case .lessons:
                LessonsView(chapter: chapter) { stage = .quiz }
            case .quiz:
                QuizView(title: "Quick check", questions: quizQuestions) { finish() }
            case .token:
                TokenUnlockView(chapter: chapter, line: tokenLine, hidden: store.isFree, onOffer: { offer = Offer(id: "Keep the \(chapter.title) token, and win one for every story.") }) { dismiss() }
            }
        }
        .animation(.easeInOut(duration: 0.3), value: stage)
        .fullScreenCover(isPresented: $watching) { CinemaView(chapter: chapter) }
        .fullScreenCover(isPresented: $telling) { TellView(chapter: chapter) }
        .offer($offer)
    }

    private var tokenLine: String {
        if store.isFree { return "Story finished! Its token comes with the full version." }
        return wasNew ? "You've won this token" : "Yours, from before"
    }

    // MARK: The cover

    /// The top of both versions: the story's own scene, its name, and the
    /// different ways into it.
    @ViewBuilder private var top: some View {
        TokenScene(chapter: chapter)
            .frame(height: 210)
            .clipShape(RoundedRectangle(cornerRadius: Radius.lg, style: .continuous))
        VStack(spacing: 2) {
            Txt(chapter.title, .hero, align: .center)
            if !chapter.honorific.isEmpty { Txt(chapter.honorific, .arabicSmall, color: Palette.goldDeep, align: .center) }
        }
        .frame(maxWidth: .infinity)
        Picker("Version", selection: Binding(get: { showFull }, set: { full = $0 })) {
            Text("Short version").tag(false)
            Text("Full story").tag(true)
        }
        .pickerStyle(.segmented)
        WideBox(icon: "play.rectangle.fill", title: "Watch it", detail: "Sit back while it's told to you", trailing: "") { watching = true }
    }

    private var shortPage: some View {
        Page(title: chapter.subtitle) {
            top
            StoryText(paras: chapter.short)
            if let dua = chapter.dua { DuaCard(dua: dua) }
        } footer: {
            AppButton("Finish story", icon: "checkmark") { stage = .lessons }
        }
    }

    private var contents: some View {
        Page(title: chapter.subtitle) {
            top
            HStack {
                Txt("\(chapter.parts.count) chapters", .heading)
                Spacer()
                Txt("\(readCount) read", .small, color: Palette.goldDeep)
            }
            ProgressBar(value: Double(readCount) / Double(max(1, chapter.parts.count)))
            ForEach(Array(chapter.parts.enumerated()), id: \.offset) { index, part in
                partRow(index, part)
            }
            if let dua = chapter.dua { DuaCard(dua: dua) }
            if store.isDone(chapter) || nextPart == nil {
                WideBox(icon: "person.2.wave.2.fill", title: "Tell it to someone", detail: "We'll help you remember", trailing: "+10 pts") { telling = true }
            }
        } footer: {
            if let next = nextPart {
                AppButton(readCount == 0 ? "Start the story" : "Continue: \(chapter.parts[next].title)") { stage = .part(next) }
            } else {
                AppButton("Finish story", icon: "checkmark") { stage = .lessons }
            }
        }
    }

    private func partRow(_ index: Int, _ part: StoryPart) -> some View {
        let read = store.hasRead(index, of: chapter)
        let look = UnitLook.of(chapter)
        return Button { stage = .part(index) } label: {
            HStack(spacing: Space.md) {
                ZStack {
                    Circle().fill(read ? Palette.gold : look.fill)
                    Circle().strokeBorder(look.accent.opacity(0.6), lineWidth: 1)
                    if read {
                        Image(systemName: "checkmark").font(.system(size: 16, weight: .bold)).foregroundStyle(Palette.night)
                    } else {
                        Txt("\(index + 1)", .bodyStrong, color: look.accent)
                    }
                }
                .frame(width: 42, height: 42)
                Txt(part.title, .question)
                Spacer(minLength: 0)
                Image(systemName: "chevron.right").font(.system(size: 14, weight: .bold)).foregroundStyle(Palette.gold)
            }
            .padding(Space.sm)
            .background(Palette.card, in: RoundedRectangle(cornerRadius: Radius.md, style: .continuous))
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel("Chapter \(index + 1), \(part.title)")
        .accessibilityValue(read ? "Read" : "")
    }

    // MARK: Moving on

    private func finishedPart(_ index: Int) {
        store.readPart(index, of: chapter)
        Haptic.good()
        if index + 1 < chapter.parts.count { stage = .part(index + 1) } else { stage = .cover }
    }

    private func finish() {
        wasNew = !store.isDone(chapter)
        store.finish(chapter)
        stage = .token
    }
}

/// The chapter's scene as a moving picture for the top of a page.
struct TokenScene: View {
    let chapter: Chapter
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30.0, paused: reduceMotion)) { timeline in
            let t = timeline.date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: 10000)
            Canvas { ctx, size in
                // Scenes need some height, so a wide box shows the middle of a square.
                let side = Double(max(size.width, size.height))
                let top = (Double(size.height) - side) * 0.55
                let pen = Pen(ctx: ctx).at((Double(size.width) - side) / 2, top, side / 400)
                drawToken(chapter.id, pen, 400, 400, t, 1)
            }
        }
        .accessibilityHidden(true)
    }
}

// MARK: - Reading

/// Paragraphs with a listen button. The words light up as they're read aloud.
struct StoryText: View {
    let paras: [Para]
    @Environment(Store.self) private var store
    @Environment(\.storyScroll) private var scroll
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var narrator = Narrator()
    @State private var opened: Set<Int> = []

    private var lines: [Narrator.Line] { paras.map { Narrator.Line(file: $0.audio, text: $0.text) } }

    var body: some View {
        VStack(alignment: .leading, spacing: Space.md) {
            listenBar
            ForEach(Array(paras.enumerated()), id: \.offset) { index, para in
                paragraph(index, para).id(Self.spot(index))
            }
        }
        .keepsAwake(narrator.playing)
        .onChange(of: narrator.current) { _, now in follow(now) }
        .onDisappear { narrator.stop() }
    }

    private static func spot(_ index: Int) -> String { "paragraph\(index)" }

    /// Keeps the paragraph being read near the top of the page.
    private func follow(_ index: Int?) {
        guard let index, index > 0 else { return }
        withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.6)) {
            scroll?.scrollTo(Self.spot(index), anchor: .top)
        }
    }

    private var listenBar: some View {
        Button { narrator.toggle(lines) } label: {
            HStack(spacing: Space.sm) {
                Image(systemName: narrator.playing ? "pause.fill" : "play.fill")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(Palette.green)
                    .frame(width: 46, height: 46)
                    .background(Palette.gold, in: Circle())
                VStack(alignment: .leading, spacing: 2) {
                    Txt(narrator.playing ? "Listening" : (narrator.paused ? "Paused" : "Listen"), .bodyStrong, color: Palette.white)
                    Txt("The words light up as you listen", .small, color: Palette.goldSoft)
                }
                Spacer(minLength: 0)
                Image(systemName: "waveform")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundStyle(Palette.gold)
                    .symbolEffect(.variableColor.iterative, isActive: narrator.playing)
            }
            .padding(Space.sm)
            .background(Palette.green, in: RoundedRectangle(cornerRadius: Radius.md, style: .continuous))
        }
        .buttonStyle(PressStyle())
    }

    private func paragraph(_ index: Int, _ para: Para) -> some View {
        let always = store.data.depth == 2
        let showing = always || opened.contains(index)
        let reading = narrator.current == index
        return VStack(alignment: .leading, spacing: 4) {
            Txt(para.text, .story)
            if showing { SourceLine(text: para.source) }
            HStack {
                if !always {
                    Button {
                        withAnimation(.easeOut(duration: 0.2)) { toggle(index) }
                    } label: {
                        Txt(showing ? "Hide source" : "Source", .small, color: Palette.goldDeep)
                            .frame(minHeight: 32)
                    }
                    .buttonStyle(.plain)
                }
                Spacer(minLength: 0)
                // The listen button may have scrolled away by now.
                if reading {
                    Button { narrator.toggle(lines) } label: {
                        Label(narrator.playing ? "Pause" : "Play", systemImage: narrator.playing ? "pause.fill" : "play.fill")
                            .font(TextStyle.small.font)
                            .foregroundStyle(Palette.green)
                            .frame(minWidth: 88, minHeight: 44)
                    }
                    .buttonStyle(PressStyle())
                }
            }
        }
        .padding(Space.sm)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(reading ? Palette.goldSoft : Color.clear, in: RoundedRectangle(cornerRadius: Radius.sm, style: .continuous))
    }

    private func toggle(_ index: Int) {
        if opened.contains(index) {
            opened.remove(index)
        } else {
            opened.insert(index)
        }
    }
}

private struct StoryScrollKey: EnvironmentKey {
    static let defaultValue: ScrollViewProxy? = nil
}

extension EnvironmentValues {
    /// The page's scroll view, so a story can move it along as it's read aloud.
    var storyScroll: ScrollViewProxy? {
        get { self[StoryScrollKey.self] }
        set { self[StoryScrollKey.self] = newValue }
    }
}

/// A scroll view that a story inside it can move.
struct FollowingScroll<Content: View>: View {
    @ViewBuilder var content: () -> Content

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView { content().environment(\.storyScroll, proxy) }
        }
    }
}

struct PartView: View {
    let chapter: Chapter
    let index: Int
    let onBack: () -> Void
    let onNext: () -> Void

    private var part: StoryPart { chapter.parts[index] }

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: Space.md) {
                RoundButton(icon: "chevron.left", label: "All chapters", action: onBack)
                ProgressBar(value: Double(index + 1) / Double(chapter.parts.count))
            }
            .padding(.horizontal, Space.lg)
            .padding(.vertical, Space.xs)
            FollowingScroll {
                VStack(alignment: .leading, spacing: Space.md) {
                    Txt("\(chapter.title), chapter \(index + 1)", .small, color: Palette.goldDeep)
                    Txt(part.title, .hero)
                    StoryText(paras: part.paras)
                }
                .frame(maxWidth: maxContentWidth, alignment: .leading)
                .frame(maxWidth: .infinity)
                .padding(.horizontal, Space.lg)
                .padding(.top, Space.sm)
                .padding(.bottom, Space.xxl)
            }
            AppButton(index + 1 < chapter.parts.count ? "Next chapter" : "The end", action: onNext)
                .frame(maxWidth: maxContentWidth)
                .padding(.horizontal, Space.lg)
                .padding(.bottom, Space.sm)
        }
        .background(Palette.cream.ignoresSafeArea())
        .preferredColorScheme(.light)
    }
}

struct DuaCard: View {
    let dua: Dua

    var body: some View {
        CardBox(fill: Palette.green, border: Palette.gold) {
            Txt("THE DUA", .label, color: Palette.gold)
            Text(verbatim: dua.arabic)
                .font(TextStyle.arabic.font)
                .foregroundStyle(Palette.white)
                .multilineTextAlignment(.center)
                .lineSpacing(10)
                .frame(maxWidth: .infinity)
                .environment(\.layoutDirection, .rightToLeft)
            Txt(dua.meaning, .story, color: Palette.cream, align: .center).frame(maxWidth: .infinity)
            Txt(dua.source, .small, color: Palette.gold, align: .center).frame(maxWidth: .infinity)
        }
    }
}

struct LessonsView: View {
    let chapter: Chapter
    let onContinue: () -> Void
    @State private var shown = 0

    var body: some View {
        Page(title: "What we learn") {
            SamiSays("Here's what to take away.")
            ForEach(Array(chapter.lessons.enumerated()), id: \.offset) { index, lesson in
                if index < shown {
                    CardBox(fill: Palette.card, border: Palette.gold) {
                        Txt(lesson.text, .story)
                        if let source = lesson.source {
                            SourceLine(text: source)
                        } else {
                            Txt("A reflection from the Suaal team", .small, color: Palette.muted)
                        }
                    }
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
        } footer: {
            AppButton("Continue", action: onContinue)
        }
        .task {
            for count in 1...max(1, chapter.lessons.count) {
                try? await Task.sleep(for: .milliseconds(350))
                withAnimation(.spring(duration: 0.5)) { shown = count }
            }
        }
    }
}
