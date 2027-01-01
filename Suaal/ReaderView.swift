import SwiftUI

/// Reads one chapter, aloud or in silence. A lit window marks the passage being
/// read, the page follows the voice, and every passage shows its source.
struct ReaderView: View {
    let chapter: Chapter
    let part: StoryPart
    let line: String                // "Nuh, chapter 2 of 8"
    let shortLine: String           // the same for very large text
    let startAt: Double
    let listen: Bool
    let action: String              // what the button at the end says
    let onClose: () -> Void
    var onChapters: (() -> Void)? = nil
    var onStop: (Double) -> Void = { _ in }
    var sleeps = false              // lets the screen turn off while it plays
    let onAction: (Bool) -> Void    // whether they were listening

    @Environment(Store.self) private var store
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.scenePhase) private var phase
    @State private var narrator = Narrator()
    @State private var expanded = false
    @State private var following = true
    @State private var showLook = false
    @State private var heights: [Int: CGFloat] = [:]
    @State private var pageHeight: CGFloat = 600
    @State private var atEnd = false        // the button at the end is on screen
    @State private var heard = false        // they've played it since opening the page
    @State private var tops = Tops()

    /// Where each passage is on the page. Not watched, as it changes with every
    /// bit of scrolling and nothing is drawn from it.
    private final class Tops { var y: [Int: CGFloat] = [:] }

    /// The place to come back to: where the voice is, or for someone reading in
    /// silence, the passage at the top of the page.
    private var stopping: Double {
        if heard { return narrator.ended ? 0 : narrator.time }
        let top = tops.y.filter { $0.value < 60 }.keys.max() ?? 0
        return narrator.beginning(of: top)
    }
    @ScaledMetric(relativeTo: .largeTitle) private var size: CGFloat = 20
    @ScaledMetric(relativeTo: .largeTitle) private var gutter: CGFloat = 26

    /// Each passage has this many places the page can scroll to, so a passage
    /// longer than the screen keeps up with the voice too.
    private static let steps = 8

    private struct Spot: Hashable {
        let passage: Int
        let step: Int
    }

    private var world: World { World.of(chapter) }
    private var paper: Paper { world.paper(dark: store.data.darkPage ?? false) }
    private var big: Bool { typeSize.isAccessibilitySize }
    private var textSize: CGFloat { size * (1 + CGFloat(store.data.textStep ?? 0) * 0.15) }
    private var spot: Spot { Spot(passage: narrator.current, step: Int(narrator.part * Double(Self.steps - 1))) }

    var body: some View {
        ScrollViewReader { scroll in
            VStack(spacing: 0) {
                header
                ScrollView {
                    VStack(alignment: .leading, spacing: 6) {
                        ForEach(Array(part.paras.enumerated()), id: \.offset) { index, para in
                            passage(index, para)
                        }
                        PageButton(action, paper: paper) {
                            onAction(narrator.playing || narrator.ended)
                        }
                        .padding(.top, Space.sm)
                        .onGeometryChange(for: CGFloat.self) { $0.frame(in: .named("page")).minY } action: { atEnd = $0 < pageHeight }
                        .id("action")
                    }
                    .padding(.horizontal, 18)
                    .padding(.top, Space.xs)
                    .padding(.bottom, Space.lg)
                    .frame(maxWidth: maxContentWidth + 40)
                    .frame(maxWidth: .infinity)
                }
                .coordinateSpace(name: "page")
                .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { pageHeight = $0 }
                .simultaneousGesture(DragGesture(minimumDistance: 10).onChanged { _ in
                    if following && narrator.playing { following = false }
                })
                .softEdges(paper.page)
                // At the end it moves to the top, out of the way of the button.
                .overlay(alignment: atEnd ? .top : .bottom) {
                    if !following && narrator.playing { backToVoice(scroll) }
                }
                PlayerBar(narrator: narrator, world: world, expanded: $expanded, onChapters: onChapters) {
                    if !narrator.playing && !narrator.ended { recentre(scroll) }
                    following = true
                }
            }
            .onChange(of: spot) { was, now in follow(was, now, scroll) }
            .onChange(of: narrator.playing) { _, now in if now { heard = true } }
            .onChange(of: narrator.ended) { _, ended in
                guard ended, following else { return }
                withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.6)) { scroll.scrollTo("action") }
            }
            .onAppear {
                narrator.rate = store.data.speed ?? 1
                narrator.load(part.paras, at: startAt)
                narrator.showOnLockScreen(chapter.title, detail: part.title, art: Painting.name(for: chapter, lit: true))
                if listen {
                    expanded = !big
                    narrator.play()
                }
                guard narrator.current > 0 else { return }
                Task { scroll.scrollTo(Spot(passage: narrator.current, step: 0), anchor: UnitPoint(x: 0, y: 0.06)) }
            }
        }
        .foregroundStyle(paper.ink)
        .background(paper.page.ignoresSafeArea())
        .keepsAwake(narrator.playing && !sleeps)
        .onChange(of: phase) { _, now in if now != .active { onStop(stopping) } }
        .onDisappear {
            onStop(stopping)
            narrator.stop()
        }
        .sheet(isPresented: $showLook) { LookSheet() }
        .preferredColorScheme(store.data.darkPage ?? false ? .dark : .light)
    }

    // MARK: Header

    private var header: some View {
        HStack(spacing: Space.xs) {
            Button(action: onClose) {
                Image(systemName: "chevron.down").iconSize(.title3).frame(minWidth: 44, minHeight: 44).contentShape(Rectangle())
            }
            .accessibilityLabel("Close the story")
            VStack(spacing: 1) {
                if !big { Text(verbatim: part.title).font(.system(.body, weight: .semibold)) }
                Text(verbatim: big ? shortLine : line)
                    .font(.system(big ? .body : .footnote, weight: big ? .semibold : .regular))
                    .foregroundStyle(big ? paper.ink : paper.sub)
            }
            .multilineTextAlignment(.center)
            .lineLimit(2)
            .frame(maxWidth: .infinity)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("\(part.title). \(line)")
            .accessibilityAddTraits(.isHeader)
            Button { showLook = true } label: {
                Text(verbatim: "Aa").iconSize(.title3, design: .serif).frame(minWidth: 44, minHeight: 44).contentShape(Rectangle())
            }
            .accessibilityLabel("Text size and page colour")
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 4)
    }

    // MARK: Passages

    private func passage(_ index: Int, _ para: Para) -> some View {
        let here = narrator.started && narrator.current == index && !narrator.ended
        let dim = narrator.playing && !here
        return VStack(alignment: .leading, spacing: 0) {
            Text(verbatim: para.text.glued)
                .font(.system(size: textSize, design: .serif))
                .lineSpacing(textSize * 0.24)
                .foregroundStyle(dim ? paper.sub : paper.ink)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
                .onTapGesture { play(index) }
                .accessibilityValue(here ? (narrator.playing ? "Being read" : "You stopped here") : "")
                .accessibilityAction(named: "Listen from here") { play(index) }
                .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { heights[index] = $0 }
                .background {
                    VStack(spacing: 0) {
                        ForEach(0..<Self.steps, id: \.self) { Color.clear.id(Spot(passage: index, step: $0)) }
                    }
                    .accessibilityHidden(true)
                }
            SourceLine(text: para.source, color: paper.link)
        }
        .onGeometryChange(for: CGFloat.self) { $0.frame(in: .named("page")).minY } action: { tops.y[index] = $0 }
        .padding(.leading, gutter)
        .overlay(alignment: .topLeading) {
            if here {
                Group {
                    if narrator.playing { MiniWindow().fill(paper.mark) } else { MiniWindow().stroke(paper.mark, lineWidth: 2) }
                }
                .frame(width: gutter * 0.56, height: gutter * 0.7)
                .padding(.top, textSize * 0.18)
                .offset(y: markOffset(index))
                .animation(reduceMotion ? nil : .easeInOut(duration: 0.6), value: spot)
                .accessibilityHidden(true)
            }
        }
        .animation(.easeOut(duration: 0.25), value: dim)
    }

    private func isLong(_ index: Int) -> Bool { (heights[index] ?? 0) > pageHeight * 0.7 }

    /// In a passage longer than the screen, the marker moves down with the voice.
    private func markOffset(_ index: Int) -> CGFloat {
        isLong(index) ? (heights[index] ?? 0) * CGFloat(spot.step) / CGFloat(Self.steps) : 0
    }

    /// Tapping a passage reads from there.
    private func play(_ index: Int) {
        following = true
        narrator.go(to: index)
        narrator.play()
    }

    // MARK: Following the voice

    private func follow(_ was: Spot, _ now: Spot, _ scroll: ScrollViewProxy) {
        guard following, narrator.playing else { return }
        let long = isLong(now.passage)
        // A passage that fits is brought up once. A longer one moves with the voice.
        guard now.passage != was.passage || long else { return }
        let step = long ? now.step : 0
        let y = step > 0 ? 0.35 : 0.05
        withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.6)) {
            scroll.scrollTo(Spot(passage: now.passage, step: step), anchor: UnitPoint(x: 0, y: y))
        }
    }

    private func backToVoice(_ scroll: ScrollViewProxy) -> some View {
        Button {
            following = true
            recentre(scroll)
        } label: {
            Label("Back to the voice", systemImage: "text.line.first.and.arrowtriangle.forward")
                .font(.system(.subheadline, weight: .semibold))
                .foregroundStyle(paper.buttonText)
                .padding(.horizontal, 18)
                .frame(minHeight: 44)
                .background(paper.button, in: Capsule())
                .shadow(color: .black.opacity(0.2), radius: 8, y: 3)
        }
        .buttonStyle(PressStyle())
        .padding(.vertical, Space.sm)
        .transition(.opacity)
    }

    private func recentre(_ scroll: ScrollViewProxy) {
        let long = isLong(spot.passage)
        withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.5)) {
            scroll.scrollTo(Spot(passage: spot.passage, step: long ? spot.step : 0), anchor: UnitPoint(x: 0, y: long && spot.step > 0 ? 0.35 : 0.05))
        }
    }
}

// MARK: - The player

/// Folded, it says where the audio is and has one big button. Open, it has the
/// rest. Reading in silence keeps it folded.
struct PlayerBar: View {
    let narrator: Narrator
    let world: World
    @Binding var expanded: Bool
    let onChapters: (() -> Void)?
    let onPlay: () -> Void

    @Environment(Store.self) private var store
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private static let speeds: [Double] = [0.8, 1, 1.25, 1.5]

    var body: some View {
        VStack(spacing: 0) {
            if expanded { open } else { folded }
        }
        .foregroundStyle(Lamp.cream)
        .frame(maxWidth: maxContentWidth)
        .frame(maxWidth: .infinity)
        .background(world.wall.ignoresSafeArea(edges: .bottom))
        .overlay(alignment: .topLeading) {
            if !expanded { progressLine }
        }
        .gesture(DragGesture(minimumDistance: 20).onEnded { value in
            guard abs(value.translation.height) > abs(value.translation.width) else { return }
            fold(value.translation.height > 0)
        })
        .environment(\.colorScheme, .dark)
    }

    private func fold(_ down: Bool) {
        withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.25)) { expanded = !down }
    }

    private var progressLine: some View {
        GeometryReader { geo in
            Rectangle().fill(Lamp.glow).frame(width: geo.size.width * (narrator.total > 0 ? narrator.time / narrator.total : 0), height: 3)
        }
        .frame(height: 3)
        .accessibilityHidden(true)
    }

    // MARK: Folded

    private var title: String {
        if narrator.playing { return "Listening" }
        if narrator.ended { return "Listen again" }
        return narrator.started ? "Resume the audio" : "Listen"
    }

    private var folded: some View {
        HStack(spacing: 10) {
            icon("chevron.up", "Show all the controls") { fold(false) }
            VStack(alignment: .leading, spacing: 1) {
                if !typeSize.isAccessibilitySize { Text(verbatim: title).font(.system(.body, weight: .semibold)) }
                Text(verbatim: "\(clock(narrator.shownTime)) of \(clock(narrator.total.rounded()))").font(.system(.footnote)).monospacedDigit()
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("\(title), \(spokenLength(narrator.time)) of \(spokenLength(narrator.total))")
            Spacer(minLength: 0)
            if narrator.started { icon("gobackward.10", "Back 10 seconds") { narrator.skip(-10) } }
            playButton(52)
        }
        .padding(.horizontal, 16)
        .padding(.top, 13)
        .padding(.bottom, 8)
    }

    // MARK: Open

    private var open: some View {
        VStack(spacing: 2) {
            Button { fold(true) } label: {
                Capsule().fill(Color.white.opacity(0.5)).frame(width: 38, height: 4).frame(width: 120, height: 24).contentShape(Rectangle())
            }
            .accessibilityLabel("Hide the controls")
            Scrubber(narrator: narrator)
            HStack {
                if let onChapters { icon("list.bullet", "All chapters", onChapters) } else { Color.clear.frame(width: 48, height: 48).accessibilityHidden(true) }
                Spacer(minLength: 0)
                icon("gobackward.10", "Back 10 seconds", size: 26) { narrator.skip(-10) }
                Spacer(minLength: 0)
                playButton(64)
                Spacer(minLength: 0)
                icon("goforward.10", "Forward 10 seconds", size: 26) { narrator.skip(10) }
                Spacer(minLength: 0)
                speed
            }
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 8)
    }

    private var speed: some View {
        Menu {
            Picker("Speed", selection: Binding(get: { narrator.rate }, set: { rate in
                narrator.rate = rate
                store.data.speed = rate
            })) {
                ForEach(Self.speeds, id: \.self) { Text(verbatim: label($0)).tag($0) }
            }
        } label: {
            Text(verbatim: label(narrator.rate)).font(.system(size: 17, weight: .bold)).lineLimit(1).fixedSize().frame(minWidth: 48, minHeight: 48)
        }
        .accessibilityLabel("Speed")
        .accessibilityValue(label(narrator.rate))
    }

    private func label(_ rate: Double) -> String { rate.formatted(.number.precision(.fractionLength(0...2))) + "×" }

    private func icon(_ name: String, _ label: String, size: CGFloat = 21, _ action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: name).iconSize(size > 22 ? .title : .title3).frame(minWidth: 48, minHeight: 48).contentShape(Rectangle())
        }
        .accessibilityLabel(label)
    }

    private func playButton(_ size: CGFloat) -> some View {
        Button {
            Haptic.tap()
            onPlay()
            narrator.toggle()
        } label: {
            Image(systemName: narrator.playing ? "pause.fill" : "play.fill")
                .font(.system(size: size * 0.42, weight: .bold))
                .foregroundStyle(Lamp.ink)
                .frame(width: size, height: size)
                .background(Lamp.glow, in: Circle())
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel(narrator.playing ? "Pause" : "Play")
    }
}

/// Drag anywhere along it to move through the chapter.
struct Scrubber: View {
    let narrator: Narrator
    @State private var dragged: Double?

    private var shown: Double { dragged ?? narrator.shownTime }

    var body: some View {
        HStack(spacing: 10) {
            Text(verbatim: clock(shown))
            GeometryReader { geo in
                let share = narrator.total > 0 ? shown / narrator.total : 0
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.white.opacity(0.28)).frame(height: 5)
                    Capsule().fill(Lamp.glow).frame(width: max(5, geo.size.width * min(1, share)), height: 5)
                    Circle().fill(.white).frame(width: dragged == nil ? 18 : 24, height: dragged == nil ? 18 : 24)
                        .position(x: geo.size.width * min(1, share), y: 22)
                }
                .frame(height: 44)
                .contentShape(Rectangle())
                .highPriorityGesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { dragged = min(1, max(0, $0.location.x / geo.size.width)) * narrator.total }
                        .onEnded { _ in
                            if let dragged { narrator.seek(to: dragged) }
                            dragged = nil
                        }
                )
            }
            .frame(height: 44)
            Text(verbatim: clock(narrator.total.rounded()))
        }
        .font(.system(.footnote, weight: .medium))
        .monospacedDigit()
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)       // the same times are larger on the folded player
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Place in the chapter")
        .accessibilityValue("\(spokenLength(narrator.time)) of \(spokenLength(narrator.total))")
        .accessibilityAdjustableAction { narrator.skip($0 == .increment ? 5 : -5) }
    }
}

// MARK: - Aa

struct LookSheet: View {
    @Environment(Store.self) private var store
    @Environment(\.dismiss) private var dismiss

    private var step: Int { store.data.textStep ?? 0 }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Space.md) {
                HStack {
                    Txt("Reading", .heading)
                    Spacer()
                    Button("Done") { dismiss() }.font(.system(.body, weight: .semibold)).frame(minHeight: 44)
                }
                HStack(spacing: Space.sm) {
                    size("Smaller", 16, step > -1) { store.data.textStep = step - 1 }
                    size("Larger", 26, step < 3) { store.data.textStep = step + 1 }
                }
                Picker("Page", selection: Binding(get: { store.data.darkPage ?? false }, set: { store.data.darkPage = $0 })) {
                    Text("Light page").tag(false)
                    Text("Dark page").tag(true)
                }
                .pickerStyle(.segmented)
            }
            .padding(Space.lg)
        }
        .foregroundStyle(Palette.ink)
        .scrollBounceBehavior(.basedOnSize)
        .background(Palette.cream.ignoresSafeArea())
        .environment(\.colorScheme, .light)
        .presentationDetents([.height(230), .medium])
        .presentationDragIndicator(.visible)
    }

    private func size(_ label: String, _ points: CGFloat, _ on: Bool, _ action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(verbatim: "A")
                .font(.system(size: points, weight: .semibold, design: .serif))
                .frame(maxWidth: .infinity, minHeight: 52)
                .background(Palette.card, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                .opacity(on ? 1 : 0.4)
        }
        .disabled(!on)
        .accessibilityLabel("\(label) text")
    }
}
