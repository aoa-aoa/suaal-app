import SwiftUI

// The things around a story: telling it, finding one for how you feel, and the
// words that come up in them.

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
            Txt(index == 0 ? "Put the phone between you, and tell it your way." : "And then?", .heading)
            CardBox(fill: Palette.green, border: Palette.gold) {
                Txt(part.title, .hero, color: Palette.white, align: .center)
                    .frame(maxWidth: .infinity, minHeight: 170)
            }
            .id(index)
            .transition(.asymmetric(insertion: .move(edge: .trailing), removal: .move(edge: .leading)).combined(with: .opacity))
            if hint {
                CardBox(fill: Palette.goldSoft, border: Palette.gold) {
                    Txt(hintText, .story)
                    if let source = part.paras.first?.source { SourceLine(text: source) }
                }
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
            if free { open = chapter } else { offer = Offer(chapter) }
        } label: {
            HStack(spacing: Space.md) {
                StoryWindow(art: Painting.name(for: chapter, lit: store.isDone(chapter)), frame: store.isDone(chapter) ? Lamp.amber : Color(hex: 0xA9A79C), thickness: 5, sillHeight: 5, overhang: 3)
                    .frame(width: 66, height: 80)
                VStack(alignment: .leading, spacing: 2) {
                    Txt(chapter.title, .question)
                    Txt(because, .small, color: Palette.muted)
                }
                Spacer(minLength: 0)
                Image(systemName: free ? "chevron.right" : "lock.fill").font(.system(size: 14, weight: .bold)).foregroundStyle(Palette.muted)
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
