import SwiftUI

// The things around a story: watching it, telling it, finding one for how you
// feel, and the words that come up in them.

// MARK: - Watch it

/// The story told aloud over its own moving scene, one paragraph at a time.
struct CinemaView: View {
    let chapter: Chapter
    var ending: String = "Done"
    var onEnd: (() -> Void)? = nil
    @Environment(\.dismiss) private var dismiss
    @State private var narrator = Narrator()
    @State private var start = Date()
    @State private var index = 0
    @State private var over = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var lines: [Narrator.Line] { chapter.short.map { Narrator.Line(file: $0.audio, text: $0.text) } }

    var body: some View {
        ZStack {
            film
            LinearGradient(colors: [Color.black.opacity(0.35), Color.clear, Color.black.opacity(0.75)], startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()
            VStack(spacing: Space.md) {
                HStack {
                    RoundButton(icon: "xmark", label: "Close") { dismiss() }
                    Spacer()
                }
                ProgressBar(value: Double(index + 1) / Double(max(1, chapter.short.count)), track: Palette.white.opacity(0.25))
                Spacer(minLength: 200)
                words
                controls
            }
            .padding(.horizontal, Space.lg)
            .padding(.bottom, Space.sm)
            .frame(maxWidth: maxContentWidth)
        }
        .keepsAwake(narrator.playing)
        .preferredColorScheme(.dark)
        .onAppear { narrator.toggle(lines) }
        .onDisappear { narrator.stop() }
        .onChange(of: narrator.current) { _, now in
            if let now {
                withAnimation(.easeInOut(duration: 0.6)) { index = now }
            } else {
                over = true
            }
        }
    }

    private var film: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30.0, paused: reduceMotion)) { timeline in
            let age = timeline.date.timeIntervalSince(start)
            Canvas { ctx, size in
                let p = reduceMotion ? 1 : min(1, age / 6)
                let zoom = 1.06 + 0.04 * sin(age * 0.10)
                let u = Double(size.width) / 390 * zoom
                let left = Double(size.width) * (1 - zoom) / 2
                drawToken(chapter.id, Pen(ctx: ctx).at(left, left, u), 390, Double(size.height) / Double(size.width) * 390, age, p)
            }
        }
        .ignoresSafeArea()
        .accessibilityHidden(true)
    }

    private var words: some View {
        ScrollView {
            Txt(chapter.short[min(index, chapter.short.count - 1)].text, .story, color: Palette.white, align: .center)
                .shadow(color: .black, radius: 6)
                .frame(maxWidth: .infinity)
                .id(index)
                .transition(.opacity)
        }
        .scrollIndicators(.hidden)
        .scrollBounceBehavior(.basedOnSize)
        .frame(maxHeight: 280)
        .defaultScrollAnchor(.center)
    }

    @ViewBuilder private var controls: some View {
        if over {
            AppButton(ending) { if let onEnd { onEnd() } else { dismiss() } }
        } else {
            Button { narrator.toggle(lines) } label: {
                Image(systemName: narrator.playing ? "pause.fill" : "play.fill")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundStyle(Palette.night)
                    .frame(width: 64, height: 64)
                    .background(Palette.gold, in: Circle())
            }
            .buttonStyle(PressStyle())
            .accessibilityLabel(narrator.playing ? "Pause" : "Play")
        }
    }
}

// MARK: - Tell it

/// Helps someone retell a story from memory: one prompt at a time, with a hint
/// if they get stuck. Telling it is how it stays with you.
struct TellView: View {
    let chapter: Chapter
    @Environment(Store.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var index = 0
    @State private var hint = false

    private var part: StoryPart { chapter.parts[index] }

    private var hintText: String {
        let text = part.paras.first?.text ?? ""
        guard let end = text.range(of: ". ") else { return text }
        return String(text[..<end.lowerBound]) + "."
    }

    var body: some View {
        Page(title: "Tell it to someone") {
            ProgressBar(value: Double(index + 1) / Double(chapter.parts.count))
            SamiSays(index == 0 ? "Put the phone between you, and tell it your way." : "And then?")
            CardBox(fill: Palette.green, border: Palette.gold) {
                Txt(part.title, .hero, color: Palette.white, align: .center)
                    .frame(maxWidth: .infinity, minHeight: 170)
            }
            .id(index)
            .transition(.asymmetric(insertion: .move(edge: .trailing), removal: .move(edge: .leading)).combined(with: .opacity))
            if hint {
                CardBox(fill: Palette.goldSoft, border: Palette.gold) { Txt(hintText, .story) }
            } else {
                AppButton("I'm stuck", icon: "lightbulb.fill", tone: .light) {
                    withAnimation(.easeOut(duration: 0.25)) { hint = true }
                }
            }
        } footer: {
            AppButton(index + 1 < chapter.parts.count ? "Next" : "I told the story") { next() }
        }
    }

    private func next() {
        if index + 1 < chapter.parts.count {
            withAnimation(.spring(duration: 0.45)) {
                index += 1
                hint = false
            }
        } else {
            store.told(chapter)
            Haptic.good()
            dismiss()
        }
    }
}

// MARK: - What do you need today?

struct MoodView: View {
    @Environment(Store.self) private var store
    @State private var picked: Mood?
    @State private var open: Chapter?
    @State private var offer: Offer?

    private let columns = [GridItem(.flexible(), spacing: Space.sm), GridItem(.flexible(), spacing: Space.sm)]

    var body: some View {
        Page(title: "What do you need today?") {
            LazyVGrid(columns: columns, spacing: Space.sm) {
                ForEach(Library.moods) { mood in
                    let on = picked == mood
                    Button {
                        Haptic.tap()
                        withAnimation(.spring(duration: 0.4)) { picked = mood }
                    } label: {
                        VStack(spacing: Space.xs) {
                            IconBadge(icon: mood.icon, size: 48)
                            Txt(mood.title, .bodyStrong, align: .center)
                        }
                        .padding(Space.md)
                        .frame(maxWidth: .infinity)
                        .background(on ? Palette.goldSoft : Palette.card, in: RoundedRectangle(cornerRadius: Radius.lg, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: Radius.lg, style: .continuous).strokeBorder(on ? Palette.gold : Palette.line, lineWidth: on ? 2 : 1))
                    }
                    .buttonStyle(PressStyle())
                    .accessibilityAddTraits(on ? .isSelected : [])
                }
            }
            if let picked {
                ForEach(picked.stories, id: \.chapter) { story in
                    if let chapter = Library.chapter(story.chapter) { row(chapter, story.because) }
                }
            }
        } footer: {
            EmptyView()
        }
        .fullScreenCover(item: $open) { ChapterView(chapter: $0) }
        .offer($offer)
    }

    private func row(_ chapter: Chapter, _ because: String) -> some View {
        let free = store.canOpen(chapter)
        return Button {
            if free { open = chapter } else { offer = Offer(id: "Read \(chapter.title), and every other story.") }
        } label: {
            HStack(spacing: Space.md) {
                TokenCoin(chapter: chapter, size: 74, unlocked: free && !store.isFree)
                VStack(alignment: .leading, spacing: 2) {
                    Txt(chapter.title, .question)
                    Txt(because, .small, color: Palette.muted)
                }
                Spacer(minLength: 0)
                Image(systemName: free ? "chevron.right" : "lock.fill").font(.system(size: 14, weight: .bold)).foregroundStyle(Palette.gold)
            }
            .padding(Space.md)
            .background(Palette.card, in: RoundedRectangle(cornerRadius: Radius.lg, style: .continuous))
        }
        .buttonStyle(PressStyle())
    }
}

// MARK: - Words to know

struct WordsView: View {
    @State private var typed = ""

    private var words: [(word: String, meaning: String)] {
        guard !typed.isEmpty else { return Library.glossary }
        return Library.glossary.filter { $0.word.localizedCaseInsensitiveContains(typed) }
    }

    var body: some View {
        Page(title: "Words to know") {
            TextField("Find a word", text: $typed)
                .font(TextStyle.body.font)
                .foregroundStyle(Palette.ink)
                .autocorrectionDisabled()
                .padding(.horizontal, Space.md)
                .frame(minHeight: 50)
                .background(Palette.card, in: RoundedRectangle(cornerRadius: Radius.md, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: Radius.md, style: .continuous).strokeBorder(Palette.line, lineWidth: 1))
            ForEach(words, id: \.word) { entry in
                VStack(alignment: .leading, spacing: 2) {
                    Txt(entry.word, .question)
                    Txt(entry.meaning, .body, color: Palette.muted)
                }
                .padding(Space.md)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Palette.card, in: RoundedRectangle(cornerRadius: Radius.md, style: .continuous))
            }
            if words.isEmpty { Txt("That word isn't here yet.", .body, color: Palette.muted) }
        } footer: {
            EmptyView()
        }
    }
}
