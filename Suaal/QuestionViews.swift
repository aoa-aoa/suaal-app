import SwiftUI

/// One question with a page to itself. Pick, check, then see the answer, the
/// reason and the source. The answers never move.
struct QuestionPage: View {
    let question: Question
    var paper: Paper = .wall
    var back: String? = nil         // the chapter it goes back to; without one there's a cross
    let heading: String
    var names = false               // says whose story it's about
    var answered: Int? = nil        // already answered, such as today's question
    let next: String
    let onCheck: (Int) -> Void
    let onBack: () -> Void
    let onNext: () -> Void

    @State private var chosen: Int?
    @State private var checked: Int?
    @AccessibilityFocusState private var onAnswer: Bool
    @ScaledMetric(relativeTo: .largeTitle) private var size: CGFloat = 27
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var story: Chapter? { Library.chapter(question.chapter) }
    private var shown: Int? { checked ?? answered }

    var body: some View {
        ScrollViewReader { scroll in
            VStack(spacing: 0) {
                header
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        if names { about.padding(.bottom, 8) }
                        Text(verbatim: question.text.glued)
                            .font(.system(size: size, weight: .semibold, design: .serif))
                            .fixedSize(horizontal: false, vertical: true)
                            .accessibilityAddTraits(.isHeader)
                        AnswerList(question: question, chosen: chosen, checked: shown, paper: paper) { chosen = $0 }
                            .padding(.top, Space.lg)
                        if shown != nil {
                            AnswerNote(question: question, paper: paper)
                                .accessibilityFocused($onAnswer)
                                .padding(.top, 18)
                                .id("why")
                                .transition(.opacity)
                        }
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, Space.xs)
                    .padding(.bottom, Space.lg)
                    .frame(maxWidth: maxContentWidth, alignment: .leading)
                    .frame(maxWidth: .infinity)
                }
                .scrollBounceBehavior(.basedOnSize)
                .softEdges(paper.page)
                PageButton(shown == nil ? "Check" : next, paper: paper, disabled: shown == nil && chosen == nil) {
                    if shown == nil { check(scroll) } else { onNext() }
                }
                .padding(.horizontal, 24)
                .padding(.vertical, Space.xs)
                .frame(maxWidth: maxContentWidth)
            }
        }
        .foregroundStyle(paper.ink)
        .background(paper.page.ignoresSafeArea())
    }

    private var header: some View {
        HStack {
            Button(action: onBack) {
                if let back {
                    Label(back, systemImage: "chevron.left").labelStyle(BackLabel())
                } else {
                    Image(systemName: "xmark").iconSize(.title3).frame(minWidth: 44, minHeight: 44).contentShape(Rectangle())
                }
            }
            .accessibilityLabel(back.map { "Back to \($0)" } ?? "Close")
            Spacer(minLength: Space.sm)
            Text(verbatim: heading)
                .font(.system(.callout, weight: .semibold))
                .foregroundStyle(paper.sub)
                .multilineTextAlignment(.trailing)
                .padding(.trailing, 10)
        }
        .padding(.horizontal, 14)
        .padding(.top, 4)
    }

    /// Left out when it would give the answer away.
    @ViewBuilder private var about: some View {
        if question.about != nil, let story {
            Text("\(Text(verbatim: story.title)) \(Text(verbatim: story.honorific.glued).font(.custom(FontName.arabicRegular, size: 19, relativeTo: .body)))")
                .font(.system(.body, weight: .semibold))
                .foregroundStyle(paper.sub)
        } else if let unit = story.flatMap(Library.unit) {
            Text(verbatim: unit.title).font(.system(.body, weight: .semibold)).foregroundStyle(paper.sub)
        }
    }

    private func check(_ scroll: ScrollViewProxy) {
        guard let chosen else { return }
        if chosen == question.answer { Haptic.good() } else { Haptic.tap() }
        withAnimation(reduceMotion ? nil : .easeOut(duration: 0.3)) { checked = chosen }
        onCheck(chosen)
        Task {
            try? await Task.sleep(for: .milliseconds(350))
            onAnswer = true
            // Only moves when the reason would be off the bottom of the page.
            withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.4)) { scroll.scrollTo("why") }
        }
    }
}

struct BackLabel: LabelStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: 6) {
            configuration.icon.iconSize(.body)
            configuration.title.font(.system(.body, weight: .semibold))
        }
        .padding(.horizontal, 6)
        .frame(minWidth: 44, minHeight: 44)
        .contentShape(Rectangle())
    }
}

/// The main button on a page of words.
struct PageButton: View {
    let title: String
    let paper: Paper
    let disabled: Bool
    let action: () -> Void

    init(_ title: String, paper: Paper, disabled: Bool = false, action: @escaping () -> Void) {
        self.title = title
        self.paper = paper
        self.disabled = disabled
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            Text(verbatim: title)
                .font(.system(.body, weight: .semibold))
                .multilineTextAlignment(.center)
                .foregroundStyle(disabled ? paper.sub : paper.buttonText)
                .padding(.horizontal, Space.md)
                .padding(.vertical, Space.xs)
                .frame(maxWidth: .infinity, minHeight: 56)
                .background(disabled ? paper.line : paper.button, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
        .buttonStyle(PressStyle())
        .disabled(disabled)
    }
}

// MARK: - Answers

/// The answers, in the order they were asked, before and after checking.
struct AnswerList: View {
    let question: Question
    let chosen: Int?
    let checked: Int?
    let paper: Paper
    let onChoose: (Int) -> Void
    @ScaledMetric(relativeTo: .body) private var dot: CGFloat = 24

    var body: some View {
        VStack(spacing: 10) {
            ForEach(Array(question.options.enumerated()), id: \.offset) { index, option in
                if let checked { result(index, option, checked) } else { choice(index, option) }
            }
        }
    }

    private func choice(_ index: Int, _ option: String) -> some View {
        let on = chosen == index
        return Button {
            Haptic.tap()
            onChoose(index)
        } label: {
            row {
                Circle()
                    .strokeBorder(on ? paper.link : paper.sub, lineWidth: on ? dot * 0.3 : 2)
                    .frame(width: dot, height: dot)
            } words: {
                Text(verbatim: option.glued).font(.system(.body, weight: .medium))
            }
            .background(paper.card, in: shape)
            .overlay(shape.strokeBorder(on ? paper.link : paper.line, lineWidth: on ? 3 : 1.5))
        }
        .buttonStyle(PressStyle())
        .accessibilityAddTraits(on ? .isSelected : [])
    }

    private func result(_ index: Int, _ option: String, _ checked: Int) -> some View {
        let right = index == question.answer
        let mine = index == checked
        let note = right ? (mine ? "Correct" : "The answer") : (mine ? "Your answer" : nil)
        let color = right ? paper.buttonText : (mine ? paper.wrong : paper.sub)
        return row {
            Image(systemName: right ? "checkmark" : "xmark")
                .font(.system(.body, weight: .bold))
                .frame(width: dot)
                .opacity(right || mine ? 1 : 0)
                .accessibilityHidden(true)
        } words: {
            VStack(alignment: .leading, spacing: 1) {
                Text(verbatim: option.glued).font(.system(.body, weight: .medium))
                if let note { Text(verbatim: note).font(.system(.footnote, weight: .semibold)) }
            }
        }
        .foregroundStyle(color)
        .background(right ? paper.button : Color.clear, in: shape)
        .overlay(shape.strokeBorder(right ? Color.clear : (mine ? paper.wrong : paper.line), lineWidth: 1.5))
        .accessibilityElement(children: .combine)
    }

    private var shape: RoundedRectangle { RoundedRectangle(cornerRadius: 16, style: .continuous) }

    private func row(@ViewBuilder mark: () -> some View, @ViewBuilder words: () -> some View) -> some View {
        HStack(spacing: 12) {
            mark()
            words().multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 11)
        .frame(maxWidth: .infinity, minHeight: 60)
        .contentShape(Rectangle())
    }
}

/// The reason, its source, and the passage it came from.
struct AnswerNote: View {
    let question: Question
    let paper: Paper

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(verbatim: question.why.glued)
                .font(.system(.title3, design: .serif))
                .fixedSize(horizontal: false, vertical: true)
            SourceLine(text: question.source, color: paper.link)
            PassageAgain(question: question, paper: paper).padding(.top, 4)
        }
        .foregroundStyle(paper.ink)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Reads out the exact passage that answers a question, and shows its words,
/// without leaving the question.
struct PassageAgain: View {
    let question: Question
    let paper: Paper
    @Environment(Store.self) private var store
    @State private var narrator = Narrator()
    @State private var open = false

    private var found: (chapter: Chapter, part: Int, para: Para)? {
        guard let id = Library.passages[question.id], let chapter = Library.chapter(question.chapter), store.canOpen(chapter) else { return nil }
        for (index, part) in chapter.parts.enumerated() {
            if let para = part.paras.first(where: { $0.audio == id }) { return (chapter, index, para) }
        }
        return nil
    }

    var body: some View {
        if let found {
            VStack(alignment: .leading, spacing: 0) {
                Button {
                    if !open {
                        narrator.load([found.para])
                        withAnimation(.easeOut(duration: 0.25)) { open = true }
                    }
                    narrator.toggle()
                } label: {
                    HStack(spacing: 14) {
                        Image(systemName: narrator.playing ? "pause.fill" : "play.fill")
                            .font(.system(size: 19, weight: .bold))
                            .foregroundStyle(Lamp.ink)
                            .frame(width: 46, height: 46)
                            .background(Lamp.glow, in: Circle())
                        VStack(alignment: .leading, spacing: 1) {
                            Text(verbatim: narrator.playing ? "Playing the passage" : "Hear this passage again").font(.system(.body, weight: .semibold))
                            Text(verbatim: detail(found)).font(.system(.subheadline)).foregroundStyle(paper.sub)
                        }
                        .multilineTextAlignment(.leading)
                        Spacer(minLength: 0)
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(PressStyle())
                if open {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(verbatim: found.para.text.glued)
                            .font(.system(.body, design: .serif))
                            .fixedSize(horizontal: false, vertical: true)
                        SourceLine(text: found.para.source, color: paper.link)
                    }
                    .padding(.horizontal, 6)
                    .padding(.top, 10)
                }
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 7)
            .background(paper.card, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).strokeBorder(paper.line, lineWidth: 1.5))
            .keepsAwake(narrator.playing)
            .onDisappear { narrator.stop() }
        }
    }

    private func detail(_ found: (chapter: Chapter, part: Int, para: Para)) -> String {
        let length = "\(Int(Narrator.length(of: found.para).rounded())) seconds"
        return store.isShort ? length : "Chapter \(found.part + 1), \(length)"
    }
}

/// A question inside a game, answered in one tap.
struct QuestionCard: View {
    let question: Question
    let picked: Int?
    let onPick: (Int) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Space.md) {
            if question.about != nil, let story = Library.chapter(question.chapter) {
                Txt(story.title, .small, color: Palette.muted)
            }
            Txt(question.text, .question)
            AnswerList(question: question, chosen: nil, checked: picked.map { $0 < 0 ? question.answer + 100 : $0 }, paper: .wall) { index in
                if index == question.answer { Haptic.good() } else { Haptic.bad() }
                onPick(index)
            }
            if picked != nil {
                VStack(alignment: .leading, spacing: 2) {
                    Txt(question.why, .story)
                    SourceLine(text: question.source)
                }
                .transition(.opacity)
            }
        }
        .animation(.easeOut(duration: 0.25), value: picked)
    }
}

// MARK: - Sources

/// A reference. Qur'an verses and numbered hadith open on quran.com and
/// sunnah.com, so anyone can check them.
struct SourceLine: View {
    let text: String
    var color: Color = Color(hex: 0x34506B)

    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            Image(systemName: "book.closed")
                .font(.system(.footnote, weight: .semibold))
                .frame(minHeight: 44)
                .accessibilityHidden(true)
            Flow(spacing: 14, lineSpacing: 0) {
                ForEach(SourceRef.parse(text)) { ref in
                    if let url = ref.url {
                        Link(destination: url) { label(ref.label).underline() }
                            .accessibilityHint("Opens the source")
                    } else {
                        label(ref.label)
                    }
                }
            }
        }
        .foregroundStyle(color)
    }

    private func label(_ words: String) -> some View {
        Text(verbatim: words)
            .font(.system(.subheadline, weight: .semibold))
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
    }
}

// MARK: - Runs of questions

struct DailyView: View {
    @Environment(Store.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var question: Question?

    var body: some View {
        // Kept from when it opened, so midnight can't swap it mid-answer.
        let today = question ?? store.dailyQuestion
        QuestionPage(
            question: today, heading: "Question of the day", names: true,
            answered: today.id == store.dailyQuestion.id ? store.dailyPick : nil, next: "Done",
            onCheck: { store.answerDaily($0, to: today) }, onBack: { dismiss() }, onNext: { dismiss() }
        )
        .onAppear { question = store.dailyQuestion }
        .preferredColorScheme(.light)
    }
}

/// The questions they missed, one at a time, with the answers in a new order.
struct RevisitView: View {
    @Environment(Store.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var queue: [Question]?
    @State private var index = 0

    var body: some View {
        let queue = queue ?? []
        ZStack {
            if index < queue.count {
                QuestionPage(
                    question: queue[index], heading: "\(index + 1) of \(queue.count) to go over", names: true,
                    next: index + 1 < queue.count ? "Next question" : "Done",
                    onCheck: { store.record(queue[index], correct: $0 == queue[index].answer) },
                    onBack: { dismiss() },
                    onNext: { if index + 1 < queue.count { index += 1 } else { dismiss() } }
                )
                .id(index)
            } else {
                Page(title: "Questions to go over") {
                    Txt("Nothing to go over right now. Any question you miss will wait for you here, until you’ve got it right on two different days.", .body, color: Palette.muted)
                } footer: { AppButton("Done") { dismiss() } }
            }
        }
        .onAppear { if self.queue == nil { self.queue = store.toGoOver.map { $0.mixed() } } }
        .preferredColorScheme(.light)
    }
}
