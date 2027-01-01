import SwiftUI

/// A story from opening it to lighting its window: its chapters, the reader,
/// the questions each chapter answers, what we learn, and the end.
struct ChapterView: View {
    enum Start { case page, read, listen }

    private enum Stage: Equatable {
        case page
        case reading(Int)
        case whole                  // every chapter in one go, with no questions
        case asking(Int, Int)       // chapter, then which of its questions
        case lessons
        case lit
    }

    @Environment(Store.self) private var store
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var chapter: Chapter
    @State private var stage: Stage = .page
    @State private var listening = false
    @State private var telling = false
    @State private var begun = false
    @State private var answers: [String: Int] = [:]     // kept if they go back to read, until the chapter is finished
    @State private var number = 0       // goes up each time the reader opens, so it starts afresh
    private let start: Start

    init(chapter: Chapter, start: Start = .page) {
        _chapter = State(initialValue: chapter)
        self.start = start
    }

    private var parts: [StoryPart] { store.parts(of: chapter) }

    var body: some View {
        ZStack {
            switch stage {
            case .page:
                StoryPage(chapter: chapter, onClose: { dismiss() }, onTell: { telling = true }, onLight: { stage = .lessons }, onWhole: { stage = .whole }) { index, listen in
                    listening = listen
                    read(index)
                }
            case .reading(let index):
                reader(index).id(number)
            case .whole:
                ReaderView(
                    chapter: chapter, part: StoryPart(title: "The whole story", paras: parts.flatMap(\.paras)),
                    line: chapter.title, shortLine: chapter.title, startAt: 0, listen: true,
                    action: "Done", onClose: { stage = .page }, sleeps: true
                ) { _ in stage = .page }
            case .asking(let index, let which):
                ask(index, which).id("\(index)-\(which)")
            case .lessons:
                LessonsView(chapter: chapter) {
                    store.finish(chapter)
                    stage = .lit
                }
            case .lit:
                LitView(chapter: chapter, count: parts.count, next: after, onNext: startNext) {
                    store.tab = .stories
                    dismiss()
                }
            }
        }
        .animation(reduceMotion ? nil : .easeInOut(duration: 0.3), value: stage)
        .fullScreenCover(isPresented: $telling) { TellView(chapter: chapter) }
        .onAppear {
            guard !begun else { return }
            begun = true
            guard start != .page else { return }
            listening = start == .listen
            carryOn()
        }
    }

    // MARK: Reading

    private func carryOn() {
        if store.isReadyToLight(chapter) { stage = .lessons } else { read(store.nextPart(of: chapter)) }
    }

    private func read(_ index: Int) {
        number += 1
        stage = .reading(index)
    }

    private func reader(_ index: Int) -> some View {
        let count = parts.count
        let questions = Library.questions(for: chapter, from: parts[index].paras)
        let place = store.place(in: chapter)
        let answered = questions.contains { answers[$0.id] != nil }
        let action = questions.isEmpty ? nextLabel(index) : answered ? "Back to the questions" : (questions.count == 1 ? "Answer the question" : "Answer \(questions.count) questions")
        return ReaderView(
            chapter: chapter, part: parts[index],
            line: store.isShort ? "\(chapter.title), short version" : "\(chapter.title), chapter \(index + 1) of \(count)",
            shortLine: store.isShort ? "Short version" : "Chapter \(index + 1) of \(count)",
            startAt: place?.part == index ? place?.seconds ?? 0 : 0,
            listen: listening, action: action,
            onClose: { dismiss() },
            onChapters: { stage = .page },
            onStop: { if !store.isComplete(chapter) { store.stopped(in: chapter, part: index, at: $0) } }
        ) { was in
            listening = was
            if questions.isEmpty { moveOn(from: index) } else {
                stage = .asking(index, questions.firstIndex { answers[$0.id] == nil } ?? questions.count - 1)
            }
        }
    }

    private func ask(_ index: Int, _ which: Int) -> some View {
        let questions = Library.questions(for: chapter, from: parts[index].paras)
        let last = which + 1 >= questions.count
        return QuestionPage(
            question: questions[which], paper: World.of(chapter).paper(dark: store.data.darkPage ?? false),
            back: store.isShort ? "The story" : "Chapter \(index + 1)",
            heading: questions.count == 1 ? "Question" : "Question \(which + 1) of \(questions.count)",
            answered: answers[questions[which].id],
            next: last ? nextLabel(index) : "Next question",
            onCheck: {
                answers[questions[which].id] = $0
                store.record(questions[which], correct: $0 == questions[which].answer)
            },
            onBack: {
                listening = false
                read(index)
            },
            onNext: { if last { moveOn(from: index) } else { stage = .asking(index, which + 1) } }
        )
        .preferredColorScheme(store.data.darkPage ?? false ? .dark : .light)
    }

    // MARK: Moving on

    /// The next chapter they haven't read. Reading a finished story again just
    /// goes in order.
    private func following(_ index: Int) -> Int? {
        if store.isComplete(chapter) { return index + 1 < parts.count ? index + 1 : nil }
        let left = parts.indices.filter { $0 != index && !store.isRead($0, of: chapter) }
        return left.first { $0 > index } ?? left.first
    }

    private func nextLabel(_ index: Int) -> String {
        following(index).map { "Go to chapter \($0 + 1)" } ?? (store.isDone(chapter) ? "Done" : "Finish the story")
    }

    private func moveOn(from index: Int) {
        let next = following(index)
        let done = store.isDone(chapter)
        _ = store.finished(index, of: chapter)
        answers = [:]
        if let next {
            read(next)
        } else if done {
            stage = .page
        } else {
            stage = .lessons
        }
    }

    /// The next story, if it's one they can open.
    private var after: Chapter? {
        guard let next = store.nextChapter, store.canOpen(next), next.id != chapter.id else { return nil }
        return next
    }

    private func startNext(_ next: Chapter) {
        chapter = next
        carryOn()
    }
}

// MARK: - A story's own page

/// Every chapter of a story, and the other ways into it.
struct StoryPage: View {
    let chapter: Chapter
    let onClose: () -> Void
    let onTell: () -> Void
    let onLight: () -> Void
    let onWhole: () -> Void
    let onOpen: (Int, Bool) -> Void
    @Environment(Store.self) private var store
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let world = World.of(chapter)
        let done = store.isDone(chapter)
        let parts = store.parts(of: chapter)
        let next = store.nextPart(of: chapter)
        let complete = store.isComplete(chapter)
        ScrollView {
            VStack(alignment: .leading, spacing: Space.lg) {
                HStack(alignment: .center, spacing: 22) {
                    StoryWindow(art: Painting.name(for: chapter, lit: done), frame: done ? Lamp.glow : world.frame, thickness: 7, sill: done ? Lamp.glow : world.frame, sillHeight: 8, overhang: 6)
                        .frame(width: typeSize.isAccessibilitySize ? 96 : 128, height: typeSize.isAccessibilitySize ? 124 : 164)
                    VStack(alignment: .leading, spacing: 4) {
                        StoryName(chapter: chapter, size: chapter.title.count > 12 ? 30 : 40)
                        Text(verbatim: chapter.subtitle).font(.system(.body)).opacity(0.9)
                    }
                }
                .padding(.leading, 6)
                if store.isReadyToLight(chapter) { WallButton("Light the window", main: true, action: onLight) }
                HStack(spacing: 10) {
                    WallButton(listenLabel, icon: "play.fill", main: !store.isReadyToLight(chapter)) { onOpen(next, true) }
                    WallButton("Read") { onOpen(next, false) }.frame(maxWidth: typeSize.isAccessibilitySize ? .infinity : 116)
                }
                Picker("Version", selection: Binding(get: { store.isShort }, set: { store.data.depth = $0 ? 0 : 1 })) {
                    Text("Full story").tag(false)
                    Text("Short version").tag(true)
                }
                .pickerStyle(.segmented)
                if parts.count > 1 {
                    more("Hear the whole story", "\(spokenLength(Narrator.length(of: parts.flatMap(\.paras)))), plays with the screen off", onWhole)
                }
                VStack(spacing: 0) {
                    ForEach(Array(parts.enumerated()), id: \.offset) { index, part in
                        row(index, part, read: store.isRead(index, of: chapter), now: index == next && !complete && !store.isReadyToLight(chapter))
                    }
                }
                if done && !store.isShort {
                    more("Tell it to someone", "We'll help you remember", onTell)
                }
                if done, let dua = chapter.dua { DuaCard(dua: dua) }
            }
            .padding(.horizontal, 24)
            .padding(.top, Space.xs)
            .padding(.bottom, Space.xxl)
            .frame(maxWidth: maxContentWidth)
            .frame(maxWidth: .infinity)
        }
        .safeAreaInset(edge: .top, spacing: 0) {
            HStack {
                Button(action: onClose) {
                    Image(systemName: "xmark").iconSize(.title3).frame(minWidth: 44, minHeight: 44)
                }
                .accessibilityLabel("Close")
                Spacer()
            }
            .padding(.horizontal, 14)
            .background(world.wall)
        }
        .foregroundStyle(Lamp.cream)
        .background(world.wall.ignoresSafeArea())
        .preferredColorScheme(.dark)
    }

    private func more(_ title: String, _ detail: String, _ action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack {
                VStack(alignment: .leading, spacing: 1) {
                    Text(verbatim: title).font(.system(.body, weight: .semibold))
                    Text(verbatim: detail).font(.system(.subheadline)).opacity(0.9)
                }
                .multilineTextAlignment(.leading)
                Spacer()
                Image(systemName: "chevron.right").iconSize(.body)
            }
            .padding(Space.md)
            .background(Color.white.opacity(0.12), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
        .buttonStyle(PressStyle())
    }

    private var listenLabel: String {
        if store.isComplete(chapter) || store.isReadyToLight(chapter) { return "Listen again" }
        return store.place(in: chapter) == nil && (store.data.partsRead[chapter.id] ?? []).isEmpty ? "Start listening" : "Carry on listening"
    }

    private func row(_ index: Int, _ part: StoryPart, read: Bool, now: Bool) -> some View {
        Button { onOpen(index, false) } label: {
            HStack(spacing: 14) {
                Group {
                    if read { MiniWindow().fill(Lamp.glow) } else { MiniWindow().stroke(now ? Lamp.cream : Color.white.opacity(0.5), lineWidth: now ? 2.6 : 1.6) }
                }
                .frame(width: 16, height: 20)
                VStack(alignment: .leading, spacing: 1) {
                    Text(verbatim: part.title).font(.system(.body, weight: .semibold))
                    Text(verbatim: spokenLength(Narrator.length(of: part.paras))).font(.system(.subheadline)).opacity(0.9)
                }
                .multilineTextAlignment(.leading)
                Spacer(minLength: 0)
                Image(systemName: "chevron.right").iconSize(.footnote).opacity(0.8)
            }
            .padding(.vertical, 9)
            .frame(minHeight: 58)
            .contentShape(Rectangle())
            .overlay(alignment: .top) { Rectangle().fill(Color.white.opacity(0.17)).frame(height: 1) }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(store.isShort ? "\(part.title), short version" : "Chapter \(index + 1), \(part.title)")
        .accessibilityValue(read ? "Read" : (now ? "Next" : ""))
    }
}

/// Buttons that sit straight on a coloured wall.
struct WallButton: View {
    let title: String
    let icon: String?
    let main: Bool
    let action: () -> Void

    init(_ title: String, icon: String? = nil, main: Bool = false, action: @escaping () -> Void) {
        self.title = title
        self.icon = icon
        self.main = main
        self.action = action
    }

    var body: some View {
        Button {
            Haptic.tap()
            action()
        } label: {
            HStack(spacing: 10) {
                if let icon { Image(systemName: icon).font(.system(.body, weight: .bold)) }
                Text(verbatim: title).font(.system(.body, weight: .semibold)).multilineTextAlignment(.center)
            }
            .foregroundStyle(main ? Lamp.ink : Lamp.cream)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, minHeight: 56)
            .background(main ? Lamp.glow : Color.white.opacity(0.13), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
        .buttonStyle(PressStyle())
    }
}

// MARK: - What we learn

struct DuaCard: View {
    let dua: Dua

    var body: some View {
        VStack(spacing: Space.sm) {
            Text(verbatim: dua.arabic)
                .font(TextStyle.arabic.font)
                .multilineTextAlignment(.center)
                .lineSpacing(10)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity)
                .environment(\.layoutDirection, .rightToLeft)
            Txt(dua.meaning, .story, color: Palette.white, align: .center)
            Txt(dua.source, .small, color: Palette.goldSoft, align: .center)
        }
        .foregroundStyle(Palette.white)
        .padding(Space.lg)
        .frame(maxWidth: .infinity)
        .background(Palette.green, in: RoundedRectangle(cornerRadius: Radius.lg, style: .continuous))
    }
}

/// What to take away, each with its source, then the dua from the story.
struct LessonsView: View {
    let chapter: Chapter
    let onContinue: () -> Void
    @Environment(Store.self) private var store

    var body: some View {
        let paper = World.of(chapter).paper(dark: store.data.darkPage ?? false)
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: Space.lg) {
                    displayText("What we learn", size: 34).accessibilityAddTraits(.isHeader)
                    ForEach(chapter.lessons, id: \.text) { lesson in
                        VStack(alignment: .leading, spacing: 2) {
                            Text(verbatim: lesson.text.glued).font(.system(.title3, design: .serif)).fixedSize(horizontal: false, vertical: true)
                            if let source = lesson.source {
                                SourceLine(text: source, color: paper.link)
                            } else {
                                Text(verbatim: "A reflection from the Suaal team").font(.system(.subheadline)).foregroundStyle(paper.sub).padding(.top, 6)
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.top, Space.sm)
                        .overlay(alignment: .top) { Rectangle().fill(paper.line).frame(height: 1) }
                    }
                    if let dua = chapter.dua { DuaCard(dua: dua) }
                }
                .padding(.horizontal, 24)
                .padding(.top, Space.xl)
                .padding(.bottom, Space.lg)
                .frame(maxWidth: maxContentWidth)
                .frame(maxWidth: .infinity)
            }
            .softEdges(paper.page)
            PageButton("Light the window", paper: paper, action: onContinue)
                .padding(.horizontal, 24)
                .padding(.vertical, Space.xs)
                .frame(maxWidth: maxContentWidth)
        }
        .foregroundStyle(paper.ink)
        .background(paper.page.ignoresSafeArea())
        .preferredColorScheme(store.data.darkPage ?? false ? .dark : .light)
    }
}

// MARK: - The end

/// The story's window lights, and stays lit. No points and no offer.
struct LitView: View {
    let chapter: Chapter
    let count: Int
    let next: Chapter?
    let onNext: (Chapter) -> Void
    let onDone: () -> Void
    @Environment(Store.self) private var store
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var lit = false

    private var title: String {
        chapter.honorific.isEmpty || chapter.title.contains("ﷺ") ? "This window is lit" : "\(chapter.title)’s window is lit"
    }

    private var line: String {
        let start = store.isShort ? "You finished the short version." : "You finished all \(count) chapters."
        guard let unit = Library.unit(of: chapter) else { return start }
        let done = unit.chapters.filter(store.isDone).count
        return "\(start) That’s \(done) of the \(unit.chapters.count) stories in \(unit.title)."
    }

    var body: some View {
        let world = World.of(chapter)
        GeometryReader { geo in
            let height = min(410, max(150, geo.size.height - 330))
            VStack(spacing: 0) {
                ScrollView {
                    VStack(spacing: 0) {
                        ZStack {
                            StoryWindow(art: Painting.name(for: chapter, lit: false), frame: world.wall, thickness: 9)
                            StoryWindow(art: Painting.name(for: chapter, lit: true), frame: Lamp.glow, thickness: 9)
                                .opacity(lit ? 1 : 0)
                        }
                        .frame(width: height * 0.76, height: height)
                        .background {
                            RadialGradient(colors: [Lamp.glow.opacity(lit ? 0.36 : 0), Lamp.glow.opacity(0)], center: .center, startRadius: 40, endRadius: height * 0.8)
                                .frame(width: height * 1.6, height: height * 1.6)
                        }
                        displayText(title, size: 38)
                            .multilineTextAlignment(.center)
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(.top, 26)
                            .accessibilityAddTraits(.isHeader)
                        Text(verbatim: line)
                            .font(.system(.body))
                            .multilineTextAlignment(.center)
                            .fixedSize(horizontal: false, vertical: true)
                            .opacity(0.88)
                            .padding(.top, 6)
                    }
                    .padding(.top, Space.lg)
                    .padding(.horizontal, 24)
                    .frame(maxWidth: .infinity)
                }
                .scrollBounceBehavior(.basedOnSize)
                .scrollClipDisabled()
                VStack(spacing: 10) {
                    if let next { WallButton("Start \(next.title)", main: true) { onNext(next) } }
                    WallButton("Back to Stories", main: next == nil, action: onDone)
                }
                .padding(.horizontal, 24)
                .padding(.vertical, Space.xs)
                .frame(maxWidth: maxContentWidth)
            }
        }
        .foregroundStyle(Lamp.cream)
        .background(world.frame.ignoresSafeArea())
        .preferredColorScheme(.dark)
        .task {
            try? await Task.sleep(for: .milliseconds(reduceMotion ? 0 : 700))
            withAnimation(reduceMotion ? nil : .easeInOut(duration: 1.4)) { lit = true }
            Haptic.good()
        }
    }
}
