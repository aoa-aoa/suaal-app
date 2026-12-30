import SwiftUI

/// Every story as a window on a pale wall. The next one comes first. The ones
/// they've finished are lit.
struct StoriesView: View {
    @Environment(Store.self) private var store
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var open: Chapter?
    @State private var reading: Chapter?
    @State private var offer: Offer?
    @State private var showMoods = false
    @State private var showWords = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                HStack {
                    displayText("Stories", size: 38).accessibilityAddTraits(.isHeader)
                    Spacer()
                    Menu {
                        Button("What do you need today?", systemImage: "heart") { showMoods = true }
                        Button("Words to know", systemImage: "character.book.closed") { showWords = true }
                    } label: {
                        Label("Find", systemImage: "magnifyingglass")
                            .font(.system(.body, weight: .semibold))
                            .frame(minWidth: 44, minHeight: 44)
                            .contentShape(Rectangle())
                    }
                    .accessibilityLabel("Find a story or a word")
                }
                .padding(.bottom, 6)
                ForEach(Array(Library.units.enumerated()), id: \.element.id) { index, unit in
                    shelf(unit, first: index == 0)
                }
            }
            .padding(.horizontal, 24)
            .padding(.bottom, Space.xl)
            .frame(maxWidth: 640)
            .frame(maxWidth: .infinity)
        }
        .foregroundStyle(Palette.ink)
        .tint(Palette.ink)
        .background(Palette.cream.ignoresSafeArea())
        .solidTop(Palette.cream)
        .fullScreenCover(item: $open) { ChapterView(chapter: $0) }
        .fullScreenCover(item: $reading) { ChapterView(chapter: $0, start: .listen) }
        .sheet(isPresented: $showMoods) { MoodView() }
        .sheet(isPresented: $showWords) { WordsView() }
        .offer($offer)
    }

    private func shelf(_ unit: LearnUnit, first: Bool) -> some View {
        let free = store.canOpen(unit)
        let next = store.homeStory
        let leads = free && !store.isDone(next) && unit.chapters.contains(next)
        let rest = unit.chapters.filter { !leads || $0.id != next.id }
        let wide = !typeSize.isAccessibilitySize && rest.count % 2 == 1
        let columns = typeSize.isAccessibilitySize ? 1 : 2
        return VStack(alignment: .leading, spacing: 14) {
            Button { offer = Offer(unit.chapters[0]) } label: {
                HStack(alignment: .firstTextBaseline) {
                    Text(verbatim: unit.title).font(.system(.title3, weight: .bold))
                    Spacer(minLength: Space.sm)
                    if free {
                        Text(verbatim: status(unit)).font(.system(.subheadline)).foregroundStyle(Palette.muted)
                    } else {
                        Label("Full version", systemImage: "lock.fill").font(.system(.subheadline)).foregroundStyle(Palette.muted)
                    }
                }
                .frame(minHeight: 44)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .allowsHitTesting(!free)
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(.isHeader)
            .accessibilityRemoveTraits(free ? .isButton : [])
            if leads { leading(next) }
            if wide, let one = rest.first { tile(one, height: 168) }
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 18, alignment: .top), count: columns), spacing: 16) {
                ForEach(wide ? Array(rest.dropFirst()) : rest) { tile($0, height: typeSize.isAccessibilitySize ? 150 : 100) }
            }
        }
        .padding(.top, first ? 0 : 8)
        .padding(.bottom, 18)
        .overlay(alignment: .top) { if !first { Rectangle().fill(Palette.line).frame(height: 1) } }
    }

    private func status(_ unit: LearnUnit) -> String {
        let lit = unit.chapters.filter(store.isDone).count
        let count = lit == 0 ? "\(unit.chapters.count) stories" : "\(lit) of \(unit.chapters.count) lit"
        return store.isFree ? count + ", all free" : count
    }

    /// The story to go on with, bigger than the rest.
    private func leading(_ chapter: Chapter) -> some View {
        let begun = !(store.data.partsRead[chapter.id] ?? []).isEmpty || store.place(in: chapter) != nil
        let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 14)) : AnyLayout(HStackLayout(spacing: 20))
        return layout {
            Button { open = chapter } label: {
                StoryWindow(art: Painting.name(for: chapter, lit: false), frame: Self.unlit, thickness: 5, sill: Self.sill, sillHeight: 6, overhang: 4)
                    .frame(width: 148, height: 166)
                    .contentShape(Rectangle())
            }
            .buttonStyle(PressStyle())
            .accessibilityHidden(true)      // the button beside it does the same
            VStack(alignment: .leading, spacing: 2) {
                Text(verbatim: begun ? "You’re reading" : "Next").font(.system(.subheadline, weight: .semibold)).foregroundStyle(Palette.muted)
                StoryName(chapter: chapter, size: chapter.title.count > 12 ? 27 : 33, color: Palette.ink)
                Text(verbatim: chapter.subtitle)
                    .font(.system(.subheadline))
                    .foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
                Button { reading = chapter } label: {
                    Group {
                        if store.isReadyToLight(chapter) { Text(verbatim: "Light the window") } else { Label(begun ? "Resume" : "Listen", systemImage: "play.fill") }
                    }
                        .multilineTextAlignment(.center)
                        .font(.system(.body, weight: .semibold))
                        .foregroundStyle(Lamp.cream)
                        .frame(maxWidth: .infinity, minHeight: 46)
                        .background(Palette.ink, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                }
                .buttonStyle(PressStyle())
                .accessibilityLabel(store.isReadyToLight(chapter) ? "Light the window" : (begun ? "Resume listening" : "Listen"))
                .padding(.top, 8)
                Button { open = chapter } label: {
                    Text(verbatim: store.isShort ? "Read it" : "All chapters")
                        .font(.system(.subheadline, weight: .semibold))
                        .underline()
                        .frame(maxWidth: .infinity, minHeight: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(PressStyle())
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.leading, 4)
    }

    private static let unlit = Color(hex: 0xC3BFB1)
    private static let sill = Color(hex: 0xAFAB9D)

    private func tile(_ chapter: Chapter, height: CGFloat) -> some View {
        let lit = store.isDone(chapter)
        let locked = !store.canOpen(chapter)
        let count = store.isShort ? "Short version" : "\(chapter.parts.count) chapters"
        return Button {
            Haptic.tap()
            if locked { offer = Offer(chapter) } else { open = chapter }
        } label: {
            VStack(spacing: 8) {
                StoryWindow(art: Painting.name(for: chapter, lit: lit), frame: lit ? Lamp.amber : Self.unlit, thickness: 5, sill: lit ? Lamp.amber : Self.sill, sillHeight: 6, overhang: 4)
                    .frame(height: height + 6)
                    .saturation(locked ? 0.45 : 1)
                    .brightness(locked ? -0.08 : 0)
                    .shadow(color: lit ? Lamp.amber.opacity(0.45) : .clear, radius: 5)
                VStack(spacing: 0) {
                    Text(verbatim: chapter.title.glued).font(.system(.body, weight: .semibold)).foregroundStyle(Palette.ink)
                    if !chapter.honorific.isEmpty {
                        Text(verbatim: chapter.honorific).font(.custom(FontName.arabicRegular, size: 16, relativeTo: .body)).foregroundStyle(Palette.ink)
                    }
                    if lit {
                        Text(verbatim: "Finished")
                    } else if locked {
                        Label(count, systemImage: "lock.fill")
                    } else {
                        Text(verbatim: count)
                    }
                }
                .multilineTextAlignment(.center)
                .font(.system(.footnote, weight: .medium))
                .foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity)
            .contentShape(Rectangle())
        }
        .buttonStyle(PressStyle())
        .foregroundStyle(Palette.ink)
        .accessibilityLabel("\(chapter.title), \(chapter.subtitle)")
        .accessibilityValue(lit ? "Finished" : (locked ? "Full version, \(count)" : count))
    }
}
