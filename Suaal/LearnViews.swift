import SwiftUI

// MARK: - The path

struct LearnView: View {
    @Environment(Store.self) private var store
    @State private var open: Chapter?
    @State private var offer: Offer?
    @State private var showMoods = false
    @State private var showWords = false

    var body: some View {
        ZStack {
            OasisView().ignoresSafeArea()
            ScrollView {
                VStack(alignment: .leading, spacing: Space.xl) {
                    VStack(alignment: .leading, spacing: 2) {
                        Txt("Your path", .hero, color: Palette.white)
                        Txt("\(store.data.done.count) of \(Library.chapters.count) chapters finished", .small, color: Palette.goldSoft)
                    }
                    VStack(spacing: Space.sm) {
                        WideBox(icon: "heart.text.square.fill", title: "What do you need today?", detail: "Find a story for how you feel", trailing: "") { showMoods = true }
                        WideBox(icon: "character.book.closed.fill", title: "Words to know", detail: "Sahabi, Ansar, Seerah and more", trailing: "") { showWords = true }
                    }
                    ForEach(Library.units) { unit in
                        if store.canOpen(unit) {
                            UnitPath(unit: unit, next: store.nextChapter) { open = $0 }
                        } else {
                            LockedUnit(unit: unit) { offer = Offer(id: "Open \(unit.title) and every other unit.") }
                        }
                    }
                }
                .frame(maxWidth: maxContentWidth)
                .frame(maxWidth: .infinity)
                .padding(Space.lg)
            }
            .scrollIndicators(.hidden)
            .fadedEdges()
        }
        .fullScreenCover(item: $open) { ChapterView(chapter: $0) }
        .sheet(isPresented: $showMoods) { MoodView() }
        .sheet(isPresented: $showWords) { WordsView() }
        .offer($offer)
    }
}

struct UnitPath: View {
    let unit: LearnUnit
    let next: Chapter?
    let onOpen: (Chapter) -> Void
    @Environment(Store.self) private var store

    private static let rowHeight: CGFloat = 132
    private static let weave: [CGFloat] = [0, 62, 0, -62]

    private func offset(_ index: Int) -> CGFloat { Self.weave[index % Self.weave.count] }

    var body: some View {
        let look = UnitLook.of(unit)
        VStack(spacing: Space.xl) {
            CardBox(fill: look.fill, border: look.accent) {
                HStack(spacing: Space.md) {
                    IconBadge(icon: unit.icon, size: 52, fill: look.accent, tint: look.fill)
                    VStack(alignment: .leading, spacing: 2) {
                        Txt(unit.label, .label, color: look.detail)
                        Txt(unit.title, .title, color: look.title)
                        Txt(unit.detail, .small, color: look.detail)
                    }
                }
            }
            ZStack(alignment: .top) {
                trail
                VStack(spacing: 0) {
                    ForEach(Array(unit.chapters.enumerated()), id: \.element.id) { index, chapter in
                        PathNode(chapter: chapter, look: look, done: store.isDone(chapter), isNext: next?.id == chapter.id) { onOpen(chapter) }
                            .frame(height: Self.rowHeight)
                            .offset(x: offset(index))
                    }
                }
            }
        }
    }

    /// The dotted trail joining the chapters.
    private var trail: some View {
        Canvas { ctx, size in
            var path = Path()
            for index in unit.chapters.indices {
                let y = Self.rowHeight * CGFloat(index) + 40
                let point = CGPoint(x: size.width / 2 + offset(index), y: y)
                if index == 0 {
                    path.move(to: point)
                } else {
                    let from = CGPoint(x: size.width / 2 + offset(index - 1), y: y - Self.rowHeight)
                    path.addCurve(to: point, control1: CGPoint(x: from.x, y: from.y + 70), control2: CGPoint(x: point.x, y: point.y - 70))
                }
            }
            ctx.stroke(path, with: .color(Palette.gold.opacity(0.7)), style: StrokeStyle(lineWidth: 6, lineCap: .round, dash: [0.1, 15]))
        }
        .frame(height: Self.rowHeight * CGFloat(unit.chapters.count))
        .accessibilityHidden(true)
    }
}

/// A later unit on the free version: it can be seen, blurred, but not opened.
struct LockedUnit: View {
    let unit: LearnUnit
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            UnitPath(unit: unit, next: nil) { _ in }
                .frame(height: 380, alignment: .top)
                .clipped()
                .blur(radius: 7)
                .allowsHitTesting(false)
                .accessibilityHidden(true)
                .overlay {
                    VStack(spacing: Space.xs) {
                        IconBadge(icon: "lock.fill", size: 58)
                        Txt(unit.title, .title, align: .center)
                        Txt("Open with the full version", .small, color: Palette.muted, align: .center)
                    }
                    .padding(Space.lg)
                    .background(Palette.card, in: RoundedRectangle(cornerRadius: Radius.lg, style: .continuous))
                }
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel("\(unit.title), locked")
    }
}

struct PathNode: View {
    let chapter: Chapter
    let look: UnitLook
    let done: Bool
    let isNext: Bool
    let action: () -> Void
    @State private var lift = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Button {
            Haptic.tap()
            action()
        } label: {
            VStack(spacing: 6) {
                ZStack {
                    Circle().fill(done ? Color(hex: 0x9C7A2E) : look.edge).offset(y: 5)
                    Circle().fill(done ? Palette.gold : look.fill)
                    Circle().strokeBorder(look.accent, lineWidth: isNext ? 4 : 2)
                    Image(systemName: chapter.icon)
                        .font(.system(size: 28, weight: .bold))
                        .foregroundStyle(done ? Palette.night : look.accent)
                }
                .frame(width: 74, height: 74)
                .overlay(alignment: .topTrailing) {
                    if done {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 24))
                            .foregroundStyle(Palette.white, Palette.right)
                    }
                }
                .overlay(alignment: .top) {
                    if isNext {
                        Text(verbatim: "START")
                            .font(TextStyle.label.font)
                            .foregroundStyle(Palette.night)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .background(Palette.goldSoft, in: Capsule())
                            .overlay(Capsule().strokeBorder(Palette.gold, lineWidth: 1.5))
                            .fixedSize()
                            .offset(y: lift ? -20 : -14)
                            .onAppear {
                                guard !reduceMotion else { return }
                                withAnimation(.easeInOut(duration: 0.8).repeatForever(autoreverses: true)) { lift = true }
                            }
                    }
                }
                Txt(chapter.title, .small, align: .center)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 3)
                    .background(Palette.card, in: Capsule())
                    .frame(width: 190)
            }
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel("\(chapter.title), \(chapter.subtitle)")
        .accessibilityValue(done ? "Finished" : (isNext ? "Next" : ""))
    }
}
