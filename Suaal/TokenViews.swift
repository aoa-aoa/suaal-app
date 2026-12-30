import SwiftUI

/// A gold coin with that story's own scene inside it. Nothing here is a
/// drawing of a prophet or a Companion.
struct TokenCoin: View {
    let chapter: Chapter
    var size: CGFloat = 104
    var unlocked: Bool = true
    var live: Bool = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            Circle().fill(ring)
            CoinEdge().foregroundStyle(unlocked ? Color(hex: 0x86651C) : Color(hex: 0x0B2C38))
            Group {
                if unlocked { scene } else { blank }
            }
            .clipShape(Circle())
            .padding(size * 0.085)
            Circle()
                .strokeBorder(unlocked ? Color(hex: 0xF7E2A4) : Palette.gold.opacity(0.35), lineWidth: max(1, size * 0.012))
                .padding(size * 0.08)
        }
        .frame(width: size, height: size)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(chapter.title) token")
        .accessibilityValue(unlocked ? "Won" : "Not won yet")
    }

    private var ring: LinearGradient {
        let gold = [Color(hex: 0xF7E2A4), Color(hex: 0xC9A24B), Color(hex: 0x8E6E2C), Color(hex: 0xE2B955)]
        let dark = [Color(hex: 0x1F5A66), Color(hex: 0x0D3F47)]
        return LinearGradient(colors: unlocked ? gold : dark, startPoint: .topLeading, endPoint: .bottomTrailing)
    }

    private var scene: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30.0, paused: !live || reduceMotion)) { timeline in
            let t = live ? timeline.date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: 10000) : 7.3
            Canvas { ctx, area in
                let k = Double(area.width) / 400
                drawToken(chapter.id, Pen(ctx: ctx).at(0, 0, k), 400, 400, t, 1)
            }
        }
    }

    private var blank: some View {
        ZStack {
            Color(hex: 0x0B2C38)
            Image(systemName: chapter.icon)
                .font(.system(size: size * 0.30, weight: .bold))
                .foregroundStyle(Palette.gold.opacity(0.40))
        }
    }
}

/// The little notches round the rim.
struct CoinEdge: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let r = rect.width / 2
        for i in 0..<48 {
            let q = Double(i) * Double.pi / 24
            let across = CGFloat(cos(q)) * r
            let down = CGFloat(sin(q)) * r
            let inner = CGPoint(x: rect.midX + across * 0.925, y: rect.midY + down * 0.925)
            let outer = CGPoint(x: rect.midX + across * 0.975, y: rect.midY + down * 0.975)
            path.move(to: inner)
            path.addLine(to: outer)
        }
        return path.strokedPath(StrokeStyle(lineWidth: max(1, rect.width * 0.014), lineCap: .round))
    }
}

// MARK: - Winning one

/// The film: the story's scene builds across the whole screen, a bolt strikes,
/// and the token spins out of the light. Tap to jump ahead.
struct TokenUnlockView: View {
    let chapter: Chapter
    let line: String
    var hidden: Bool = false        // free version: the film plays, the token stays covered
    var onOffer: (() -> Void)? = nil    // adds a way to the offer when it's covered
    let onDone: () -> Void

    private static let build = 3.6      // seconds before the bolt

    @State private var start = Date()
    @State private var struck: Date?
    @State private var landed = false
    @State private var flash = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            film
            Color.white.opacity(flash ? 0.95 : 0).ignoresSafeArea()
            bars
            if struck == nil { caption }
            if struck != nil { reveal }
        }
        .contentShape(Rectangle())
        .onTapGesture { if struck == nil { strike() } }
        .task {
            if reduceMotion {
                struck = Date()
                landed = true
                return
            }
            try? await Task.sleep(for: .seconds(Self.build))
            if !Task.isCancelled && struck == nil { strike() }
        }
        .preferredColorScheme(.dark)
    }

    private var film: some View {
        TimelineView(.animation(paused: reduceMotion)) { timeline in
            let now = timeline.date
            Canvas { ctx, size in
                let age = now.timeIntervalSince(start)
                let after = struck.map { now.timeIntervalSince($0) }
                draw(Pen(ctx: ctx), Double(size.width), Double(size.height), age, after)
            }
        }
        .ignoresSafeArea()
        .accessibilityHidden(true)
    }

    private func draw(_ pen: Pen, _ width: Double, _ height: Double, _ age: Double, _ after: Double?) {
        let part = min(1, max(0, (age - 0.5) / (Self.build - 0.7)))
        let eased = part * part * (3 - 2 * part)
        let p = after == nil ? eased : 1.0
        // A slow push in, like a camera, and a jolt when the bolt lands.
        let push = 1.0 + 0.10 * min(1, age / 6)
        let shake: Double = after.map { max(0, 0.5 - $0) * 22 * sin($0 * 70) } ?? 0
        let u = width / 390 * push
        let left = (width - width * push) / 2 + shake
        let top = (height - height * push) / 2
        drawToken(chapter.id, pen.at(left, top, u), 390, height / width * 390, age, p)
        if let after, after < 0.5 {
            let flicker = after < 0.12 || after > 0.2 ? 1.0 : 0.35
            drawBolt(pen.at(0, 0, width / 390), 390, height / width * 390, floor(after * 16), (1 - after * 2) * flicker)
        }
        let fadeIn = max(0, 1 - age / 0.9)
        pen.rect(0, 0, width, height, 0, rgb(0x000000), fadeIn)
        if let after { pen.rect(0, 0, width, height, 0, rgb(0x03111C), min(0.50, after)) }
    }

    /// Cinema bars that slide away when the token arrives.
    private var bars: some View {
        VStack {
            Color.black.frame(height: struck == nil ? 92 : 0)
            Spacer()
            Color.black.frame(height: struck == nil ? 92 : 0)
        }
        .ignoresSafeArea()
        .animation(.easeInOut(duration: 0.5), value: struck == nil)
        .accessibilityHidden(true)
    }

    private var caption: some View {
        VStack(spacing: 2) {
            Spacer()
            Txt(chapter.subtitle, .title, color: Palette.white, align: .center)
                .shadow(color: .black.opacity(0.8), radius: 8)
        }
        .padding(.bottom, 92)
        .padding(.horizontal, Space.lg)
        .transition(.opacity)
    }

    private var reveal: some View {
        VStack(spacing: Space.md) {
            Spacer()
            ZStack {
                Circle()
                    .fill(RadialGradient(colors: [Color(hex: 0xFFE9B0, opacity: 0.75), Color(hex: 0xFFE9B0, opacity: 0)], center: .center, startRadius: 40, endRadius: 190))
                    .frame(width: 380, height: 380)
                    .scaleEffect(landed ? 1 : 0.2)
                TokenCoin(chapter: chapter, size: 246, unlocked: !hidden, live: true)
                    .shadow(color: .black.opacity(0.5), radius: 22, y: 14)
                    .rotation3DEffect(.degrees(landed ? 0 : 900), axis: (x: 0, y: 1, z: 0), perspective: 0.6)
                    .scaleEffect(landed ? 1 : 0.06)
            }
            .frame(height: 300)
            VStack(spacing: 4) {
                Txt(chapter.title, .hero, color: Palette.white, align: .center)
                if !chapter.honorific.isEmpty { Txt(chapter.honorific, .arabicSmall, color: Palette.goldSoft, align: .center) }
                Txt(line, .body, color: Palette.goldSoft, align: .center)
            }
            .opacity(landed ? 1 : 0)
            .offset(y: landed ? 0 : 24)
            Spacer()
            VStack(spacing: Space.sm) {
                AppButton("Done", action: onDone)
                if hidden, let onOffer { AppButton("See the full version", tone: .light, action: onOffer) }
            }
            .opacity(landed ? 1 : 0)
        }
        .padding(Space.lg)
        .frame(maxWidth: maxContentWidth)
        .overlay { if landed { Confetti() } }
    }

    private func strike() {
        struck = Date()
        Haptic.thud()
        withAnimation(.easeOut(duration: 0.08)) { flash = true }
        withAnimation(.easeOut(duration: 0.7).delay(0.10)) { flash = false }
        withAnimation(.spring(duration: 1.5, bounce: 0.28).delay(0.15)) { landed = true }
        Task {
            try? await Task.sleep(for: .milliseconds(1100))
            Haptic.good()
        }
    }
}

// MARK: - The collection

struct TokensView: View {
    @Environment(Store.self) private var store
    @State private var replay: Chapter?
    @State private var open: Chapter?
    @State private var offer: Offer?

    private let columns = [GridItem(.adaptive(minimum: 100), spacing: Space.sm)]

    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(hex: 0x05202B), Color(hex: 0x0D3F47)], startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()
            ScrollView {
                VStack(alignment: .leading, spacing: Space.xl) {
                    VStack(alignment: .leading, spacing: 4) {
                        Txt("Your tokens", .hero, color: Palette.white)
                        Txt("\(store.data.done.count) of \(Library.chapters.count) won. Finish a story to win its token.", .body, color: Palette.goldSoft)
                    }
                    ForEach(Library.units) { unit in shelf(unit) }
                }
                .frame(maxWidth: maxContentWidth)
                .frame(maxWidth: .infinity)
                .padding(Space.lg)
            }
            .scrollIndicators(.hidden)
            .fadedEdges()
            .blur(radius: store.isFree ? 14 : 0)
            .disabled(store.isFree)
            .accessibilityHidden(store.isFree)
            if store.isFree { locked }
        }
        .fullScreenCover(item: $replay) { chapter in
            TokenUnlockView(chapter: chapter, line: chapter.subtitle) { replay = nil }
        }
        .fullScreenCover(item: $open) { ChapterView(chapter: $0) }
        .offer($offer)
    }

    private func shelf(_ unit: LearnUnit) -> some View {
        let won = unit.chapters.filter { store.isDone($0) }.count
        return VStack(alignment: .leading, spacing: Space.md) {
            HStack {
                Txt(unit.title, .heading, color: Palette.white)
                Spacer()
                Txt("\(won)/\(unit.chapters.count)", .bodyStrong, color: Palette.gold)
            }
            LazyVGrid(columns: columns, spacing: Space.md) {
                ForEach(unit.chapters) { chapter in
                    let mine = store.isDone(chapter)
                    Button {
                        Haptic.tap()
                        if mine { replay = chapter } else { open = chapter }
                    } label: {
                        VStack(spacing: 6) {
                            TokenCoin(chapter: chapter, unlocked: mine)
                            Txt(chapter.title, .small, color: mine ? Palette.white : Palette.goldSoft.opacity(0.7), align: .center)
                        }
                        .frame(maxWidth: .infinity, alignment: .top)
                    }
                    .buttonStyle(PressStyle())
                }
            }
        }
    }

    private var locked: some View {
        CardBox {
            HStack(spacing: Space.md) {
                IconBadge(icon: "lock.fill", size: 52)
                Txt("Your tokens are waiting", .title)
            }
            Txt(store.data.done.isEmpty ? "Every story has its own token to win." : "You've finished \(store.data.done.count) of \(Library.chapters.count) stories. Their tokens come with the full version.", .body, color: Palette.muted)
            AppButton("See the full version") { offer = Offer(id: "See and collect a token for every story.") }
        }
        .padding(Space.lg)
        .frame(maxWidth: maxContentWidth)
    }
}
