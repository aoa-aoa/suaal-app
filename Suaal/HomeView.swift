import SwiftUI

/// One story and one yellow button. The stories either side wait at the edges,
/// and the question of the day is always underneath.
struct HomeView: View {
    private struct Open: Identifiable {
        let chapter: Chapter
        let start: ChapterView.Start
        var id: String { chapter.id }
    }

    @Environment(Store.self) private var store
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var shown: String?
    @State private var open: Open?
    @State private var showSettings = false
    @State private var showDaily = false
    @State private var showRevisit = false
    @State private var offer: Offer?

    private var chapter: Chapter { shown.flatMap(Library.chapter) ?? store.homeStory }
    private var world: World { World.of(chapter) }
    private var done: Bool { store.isDone(chapter) }
    private var locked: Bool { !store.canOpen(chapter) }
    /// Going back over missed questions is part of the full version.
    private var goesOver: Bool { !store.isFree && !store.data.toRevisit.isEmpty }
    private var isNew: Bool { store.data.done.isEmpty && store.data.partsRead.isEmpty && (store.data.places ?? [:]).isEmpty }

    var body: some View {
        GeometryReader { geo in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    top.padding(.horizontal, 24)
                    if typeSize.isAccessibilitySize {
                        largeText.padding(.horizontal, 24)
                    } else {
                        windows(width: geo.size.width, height: min(336, max(180, geo.size.height - (goesOver ? 446 : 392))))
                        story.padding(.horizontal, 24).padding(.top, 20)
                    }
                    rows.padding(.horizontal, 24).padding(.top, 20)
                }
                .padding(.bottom, Space.md)
                .frame(maxWidth: 640)
                .frame(maxWidth: .infinity)
            }
            .scrollBounceBehavior(.basedOnSize)
            .scrollIndicators(.hidden)
        }
        .solidTop(world.wall)
        .foregroundStyle(Lamp.cream)
        .background(world.wall.ignoresSafeArea())
        .animation(reduceMotion ? nil : .easeInOut(duration: 0.35), value: chapter.id)
        .onAppear { if shown == nil { shown = store.homeStory.id } }
        .onChange(of: store.homeStory.id) { _, now in shown = now }
        .fullScreenCover(item: $open, onDismiss: { shown = store.homeStory.id }) { ChapterView(chapter: $0.chapter, start: $0.start) }
        .fullScreenCover(isPresented: $showDaily) { DailyView() }
        .fullScreenCover(isPresented: $showRevisit) { RevisitView() }
        .sheet(isPresented: $showSettings) { SettingsView() }
        .offer($offer)
    }

    private var top: some View {
        HStack {
            displayText("Suaal", size: 30).accessibilityAddTraits(.isHeader)
            Spacer()
            Button { showSettings = true } label: {
                Image(systemName: "gearshape").iconSize(.title3).frame(minWidth: 44, minHeight: 44)
            }
            .accessibilityLabel("Settings")
            .padding(.trailing, -10)
        }
        .frame(minHeight: 44)
    }

    // MARK: The windows

    private func windows(width: CGFloat, height: CGFloat) -> some View {
        let across = height * 0.824
        return ScrollView(.horizontal) {
            LazyHStack(alignment: .bottom, spacing: 26) {
                ForEach(Library.chapters) { item in
                    let lit = store.isDone(item)
                    let color = lit ? Lamp.glow : World.of(item).frame
                    StoryWindow(art: Painting.name(for: item, lit: lit), frame: color, sill: lit ? Lamp.glow : Color.white.opacity(0.18), sillHeight: 14)
                        .frame(width: across, height: height + 14)
                        .contentShape(Rectangle())
                        .onTapGesture {
                            if item.id == chapter.id { act(.page) } else { withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.35)) { shown = item.id } }
                        }
                        .scrollTransition(.interactive, axis: .horizontal) { content, phase in
                            content.scaleEffect(phase.isIdentity ? 1 : 0.86, anchor: phase.value < 0 ? .trailing : .leading)
                        }
                }
            }
            .scrollTargetLayout()
        }
        .contentMargins(.horizontal, max(0, (width - across) / 2), for: .scrollContent)
        .scrollTargetBehavior(.viewAligned)
        .scrollPosition(id: $shown, anchor: .center)
        .scrollIndicators(.hidden)
        .scrollClipDisabled()
        .frame(height: height + 14)
        .padding(.top, 8)
        .accessibilityHidden(true)      // the name underneath does the same job
    }

    /// VoiceOver moves between stories with a swipe up or down on the name.
    private func move(_ by: Int) {
        guard let here = Library.chapters.firstIndex(of: chapter), Library.chapters.indices.contains(here + by) else { return }
        shown = Library.chapters[here + by].id
    }

    // MARK: Words and buttons

    private var story: some View {
        VStack(alignment: .leading, spacing: 0) {
            name(size: chapter.title.count < 9 ? 50 : (chapter.title.count < 14 ? 42 : 34))
            details.padding(.top, 4)
            HStack(spacing: 10) { buttons }.padding(.top, 16)
        }
    }

    private var largeText: some View {
        VStack(alignment: .leading, spacing: Space.sm) {
            HStack(alignment: .center, spacing: 22) {
                if chapter.title.count < 14 {
                    StoryWindow(art: Painting.name(for: chapter, lit: done), frame: done ? Lamp.glow : world.frame, thickness: 6, sillHeight: 8, overhang: 6)
                        .frame(width: 104, height: 132)
                }
                name(size: chapter.title.count < 9 ? 44 : 32)
            }
            .padding(.leading, 6)
            details
            VStack(spacing: Space.sm) { buttons }
        }
        .padding(.top, Space.sm)
    }

    private func name(size: CGFloat) -> some View {
        StoryName(chapter: chapter, size: size)
            .accessibilityAddTraits(.isHeader)
            .accessibilityHint("Swipe up or down for another story")
            .accessibilityAdjustableAction { move($0 == .increment ? 1 : -1) }
    }

    @ViewBuilder private var details: some View {
        let parts = store.parts(of: chapter)
        let next = store.nextPart(of: chapter)
        VStack(alignment: .leading, spacing: 9) {
            if locked {
                Text(verbatim: chapter.subtitle).font(.system(.body, weight: .semibold))
                Label("Full version, \(chapter.parts.count) chapters", systemImage: "lock.fill").font(.system(.subheadline))
            } else if isNew {
                Text(verbatim: "\(chapter.subtitle). \(store.isFree ? "Your first story, and it’s free." : "Your first story.")").font(.system(.body))
            } else if store.isComplete(chapter) {
                Text(verbatim: chapter.subtitle).font(.system(.body, weight: .semibold))
                Text(verbatim: "Finished, and its window is lit").font(.system(.subheadline))
            } else if ready {
                Text(verbatim: "You’ve read every chapter").font(.system(.body, weight: .semibold))
                if !typeSize.isAccessibilitySize { ChapterWindows(read: parts.map { _ in true }, now: nil) }
            } else {
                Text(verbatim: parts[next].title).font(.system(.body, weight: .semibold))
                progress(parts, next)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    private func progress(_ parts: [StoryPart], _ next: Int) -> some View {
        let length = spokenLength(Narrator.length(of: parts[next].paras))
        let words = Text(verbatim: parts.count == 1 ? "Short version, \(length)" : "\(next + 1) of \(parts.count), \(length)")
            .font(.system(.subheadline))
            .lineLimit(1)
        return ViewThatFits(in: .horizontal) {
            if parts.count > 1 && !typeSize.isAccessibilitySize {
                HStack(spacing: 12) {
                    ChapterWindows(read: parts.indices.map { store.isRead($0, of: chapter) }, now: next)
                    words.fixedSize()
                }
            }
            words
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(parts.count == 1 ? "Short version, \(length)" : "Chapter \(next + 1) of \(parts.count), \(length)")
    }

    @ViewBuilder private var buttons: some View {
        if locked {
            WallButton("See the full version", icon: "lock.fill", main: true) { offer = Offer(chapter) }
        } else if ready {
            WallButton("Light the window", main: true) { act(.read) }
        } else {
            WallButton(store.isComplete(chapter) ? "Listen again" : (isNew ? "Start listening" : "Listen"), icon: "play.fill", main: true) { act(.listen) }
            WallButton("Read") { act(.read) }
                .frame(maxWidth: typeSize.isAccessibilitySize ? .infinity : 108)
        }
    }

    private var ready: Bool { store.isReadyToLight(chapter) }

    private func act(_ start: ChapterView.Start) {
        if locked { offer = Offer(chapter) } else { open = Open(chapter: chapter, start: start) }
    }

    // MARK: Underneath

    private var rows: some View {
        VStack(spacing: 0) {
            WallRow(title: "Question of the day", detail: store.dailyPick != nil ? "Answered" : (isNew ? "Try it" : "Not answered")) { showDaily = true }
            if goesOver {
                WallRow(title: "Questions to go over", detail: "\(store.data.toRevisit.count)") { showRevisit = true }
            }
        }
    }
}

/// One line on a coloured wall that opens something.
struct WallRow: View {
    let title: String
    var note: String? = nil
    var detail: String = ""
    var locked = false
    let action: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 2)) : AnyLayout(HStackLayout(spacing: 10))
                layout {
                    VStack(alignment: .leading, spacing: 1) {
                        Text(verbatim: title).font(.system(.body, weight: .semibold))
                        if let note { Text(verbatim: note).font(.system(.subheadline)).opacity(0.92) }
                    }
                    if !typeSize.isAccessibilitySize { Spacer(minLength: 0) }
                    if !detail.isEmpty { Text(verbatim: detail).font(.system(.subheadline)).opacity(0.92) }
                }
                if typeSize.isAccessibilitySize { Spacer(minLength: 0) }
                Image(systemName: locked ? "lock.fill" : "chevron.right").iconSize(.footnote).opacity(0.9)
            }
            .multilineTextAlignment(.leading)
            .padding(.vertical, 8)
            .frame(minHeight: 54)
            .contentShape(Rectangle())
            .overlay(alignment: .top) { Rectangle().fill(Color.white.opacity(0.17)).frame(height: 1) }
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
        .accessibilityValue(locked ? "Full version" : "")
    }
}

/// A full-width white box that opens something, on the pale pages.
struct WideBox: View {
    let icon: String
    let title: String
    let detail: String
    let trailing: String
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
                if trailing.isEmpty {
                    Image(systemName: "chevron.right").iconSize(.footnote).foregroundStyle(Palette.muted)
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
