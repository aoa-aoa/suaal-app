import SwiftUI
import UIKit

// The app's building blocks. Screens are made only from these.

struct Txt: View {
    let text: String
    let style: TextStyle
    let color: Color
    let align: TextAlignment

    init(_ text: String, _ style: TextStyle = .body, color: Color = Palette.ink, align: TextAlignment = .leading) {
        self.text = text
        self.style = style
        self.color = color
        self.align = align
    }

    var body: some View {
        Text(verbatim: text)
            .font(style.font)
            .tracking(style.tracking)
            .foregroundStyle(color)
            .multilineTextAlignment(align)
            .fixedSize(horizontal: false, vertical: true)
    }
}

struct PressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}

enum ButtonTone { case gold, green, light, ghost }

/// The chunky main button.
struct AppButton: View {
    let title: String
    var icon: String?
    var tone: ButtonTone
    var disabled: Bool
    let action: () -> Void

    init(_ title: String, icon: String? = nil, tone: ButtonTone = .gold, disabled: Bool = false, action: @escaping () -> Void) {
        self.title = title
        self.icon = icon
        self.tone = tone
        self.disabled = disabled
        self.action = action
    }

    private var fill: Color {
        switch tone {
        case .gold: return Palette.gold
        case .green: return Palette.green
        case .light: return Palette.card
        case .ghost: return Color.clear
        }
    }

    private var edge: Color {
        switch tone {
        case .gold: return Color(hex: 0x9C7A2E)
        case .green: return Palette.night
        case .light: return Palette.line
        case .ghost: return Color.clear
        }
    }

    private var textColor: Color {
        switch tone {
        case .gold: return Palette.night
        case .green: return Palette.white
        case .light, .ghost: return Palette.green
        }
    }

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: Radius.md, style: .continuous)
        Button {
            Haptic.tap()
            action()
        } label: {
            HStack(spacing: Space.xs) {
                if let icon { Image(systemName: icon).font(.system(size: 17, weight: .bold)) }
                Text(verbatim: title).font(TextStyle.bodyStrong.font)
            }
            .foregroundStyle(textColor)
            .frame(maxWidth: .infinity, minHeight: 54)
            .background(fill, in: shape)
            .background(shape.fill(edge).offset(y: 4))
        }
        .buttonStyle(PressStyle())
        .disabled(disabled)
        .opacity(disabled ? 0.45 : 1)
    }
}

@MainActor
enum Haptic {
    static func tap() { UIImpactFeedbackGenerator(style: .light).impactOccurred() }
    static func thud() { UIImpactFeedbackGenerator(style: .heavy).impactOccurred() }
    static func good() { UINotificationFeedbackGenerator().notificationOccurred(.success) }
    static func bad() { UINotificationFeedbackGenerator().notificationOccurred(.error) }
}

/// White rounded card.
struct CardBox<Content: View>: View {
    var fill: Color = Palette.card
    var border: Color = Palette.line
    @ViewBuilder var content: () -> Content

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: Radius.lg, style: .continuous)
        VStack(alignment: .leading, spacing: Space.sm) { content() }
            .padding(Space.lg)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(fill, in: shape)
            .overlay(shape.strokeBorder(border, lineWidth: 1))
    }
}

struct IconBadge: View {
    let icon: String
    var size: CGFloat = 46
    var fill: Color = Palette.green
    var tint: Color = Palette.gold

    var body: some View {
        Image(systemName: icon)
            .font(.system(size: size * 0.42, weight: .bold))
            .foregroundStyle(tint)
            .frame(width: size, height: size)
            .background(fill, in: RoundedRectangle(cornerRadius: size * 0.32, style: .continuous))
            .accessibilityHidden(true)
    }
}

/// A choice the user can pick.
struct OptionRow: View {
    let title: String
    var subtitle: String? = nil
    let icon: String
    let selected: Bool
    let action: () -> Void

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: Radius.md, style: .continuous)
        Button {
            Haptic.tap()
            action()
        } label: {
            HStack(spacing: Space.sm) {
                IconBadge(icon: icon, size: 42, fill: selected ? Palette.green : Palette.greenSoft, tint: selected ? Palette.gold : Palette.green)
                VStack(alignment: .leading, spacing: 2) {
                    Txt(title, .bodyStrong)
                    if let subtitle { Txt(subtitle, .small, color: Palette.muted) }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                Image(systemName: selected ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundStyle(selected ? Palette.green : Palette.line)
            }
            .padding(Space.sm)
            .background(selected ? Palette.goldSoft : Palette.card, in: shape)
            .overlay(shape.strokeBorder(selected ? Palette.gold : Palette.line, lineWidth: selected ? 2 : 1))
        }
        .buttonStyle(PressStyle())
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}

struct Chip: View {
    let label: String
    let selected: Bool
    let action: () -> Void

    var body: some View {
        Button {
            Haptic.tap()
            action()
        } label: {
            Text(verbatim: label)
                .font(TextStyle.small.font)
                .foregroundStyle(selected ? Palette.white : Palette.green)
                .padding(.horizontal, 14)
                .frame(minHeight: 44)
                .background(selected ? Palette.green : Palette.card, in: Capsule())
                .overlay(Capsule().strokeBorder(selected ? Palette.green : Palette.line, lineWidth: 1))
        }
        .buttonStyle(PressStyle())
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}

struct ProgressBar: View {
    let value: Double
    var color: Color = Palette.gold
    var track: Color = Palette.line

    var body: some View {
        let part = min(1, max(0, value))
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(track)
                Capsule().fill(color).frame(width: geo.size.width * part)
            }
        }
        .frame(height: 9)
        .animation(.spring(duration: 0.5), value: part)
        .accessibilityElement()
        .accessibilityLabel("Progress")
        .accessibilityValue("\(Int(part * 100)) percent")
    }
}

/// Round button used for back, close and settings.
struct RoundButton: View {
    let icon: String
    let label: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: 17, weight: .bold))
                .foregroundStyle(Palette.green)
                .frame(width: 44, height: 44)
                .background(Palette.card, in: Circle())
                .overlay(Circle().strokeBorder(Palette.line, lineWidth: 1))
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel(label)
    }
}

/// Close button, title, and a scrolling page with an optional pinned footer.
/// The games use `camp`, which puts the page on a panel over the night camp.
struct Page<Content: View, Footer: View>: View {
    let title: String
    var camp: Bool = false
    @ViewBuilder var content: () -> Content
    @ViewBuilder var footer: () -> Footer
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: Space.sm) {
                RoundButton(icon: "xmark", label: "Close") { dismiss() }
                Txt(title, .heading, color: camp ? Palette.white : Palette.ink)
                Spacer()
            }
            .padding(.horizontal, Space.lg)
            .padding(.vertical, Space.xs)
            if camp {
                ScrollView {
                    VStack(alignment: .leading, spacing: Space.md) { content() }
                        .padding(Space.md)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Palette.cream, in: RoundedRectangle(cornerRadius: Radius.lg, style: .continuous))
                        .frame(maxWidth: maxContentWidth)
                        .frame(maxWidth: .infinity)
                        .padding(.horizontal, Space.md)
                        .padding(.top, 96)
                        .padding(.bottom, Space.xl)
                }
                .scrollIndicators(.hidden)
            } else {
                FollowingScroll {
                    VStack(alignment: .leading, spacing: Space.md) { content() }
                        .frame(maxWidth: maxContentWidth, alignment: .leading)
                        .frame(maxWidth: .infinity)
                        .padding(.horizontal, Space.lg)
                        .padding(.top, Space.sm)
                        .padding(.bottom, Space.xxl)
                }
            }
            VStack(spacing: Space.sm) { footer() }
                .frame(maxWidth: maxContentWidth)
                .padding(.horizontal, Space.lg)
                .padding(.bottom, Space.sm)
        }
        .background {
            if camp {
                CampView().ignoresSafeArea()
            } else {
                Palette.cream.ignoresSafeArea()
            }
        }
        // The page itself is always light. Only the clock and battery at the
        // top change, so that they show up on the night camp.
        .environment(\.colorScheme, .light)
        .preferredColorScheme(camp ? .dark : .light)
    }
}

extension View {
    /// Fades a scrolling page out at its edges, so nothing slides under the
    /// clock or the tab bar.
    func fadedEdges() -> some View {
        mask {
            VStack(spacing: 0) {
                LinearGradient(colors: [.clear, .black], startPoint: .top, endPoint: .bottom).frame(height: 14)
                Color.black
                LinearGradient(colors: [.black, .clear], startPoint: .top, endPoint: .bottom).frame(height: 14)
            }
        }
    }

    /// Stops the screen going to sleep while `on` is true.
    func keepsAwake(_ on: Bool = true) -> some View { modifier(KeepsAwake(on: on)) }
}

private struct KeepsAwake: ViewModifier {
    let on: Bool
    @State private var holding = false

    /// How many views need the screen on. It can sleep again when none do.
    @MainActor private static var holders = 0 {
        didSet { UIApplication.shared.isIdleTimerDisabled = holders > 0 }
    }

    func body(content: Content) -> some View {
        content
            .onAppear { hold(on) }
            .onChange(of: on) { _, now in hold(now) }
            .onDisappear { hold(false) }
    }

    @MainActor private func hold(_ want: Bool) {
        guard want != holding else { return }
        holding = want
        Self.holders += want ? 1 : -1
    }
}

/// Lays chips out left to right, wrapping onto new lines.
struct Flow: Layout {
    var spacing: CGFloat = Space.xs

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = proposal.width ?? .infinity
        var x: CGFloat = 0
        var y: CGFloat = 0
        var rowHeight: CGFloat = 0
        var maxX: CGFloat = 0
        for view in subviews {
            let size = view.sizeThatFits(ProposedViewSize(width: width, height: nil))
            if x > 0 && x + size.width > width {
                x = 0
                y += rowHeight + spacing
                rowHeight = 0
            }
            x += size.width + spacing
            maxX = max(maxX, x - spacing)
            rowHeight = max(rowHeight, size.height)
        }
        return CGSize(width: min(maxX, width), height: y + rowHeight)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var x = bounds.minX
        var y = bounds.minY
        var rowHeight: CGFloat = 0
        for view in subviews {
            let size = view.sizeThatFits(ProposedViewSize(width: bounds.width, height: nil))
            if x > bounds.minX && x + size.width > bounds.maxX {
                x = bounds.minX
                y += rowHeight + spacing
                rowHeight = 0
            }
            view.place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(width: min(size.width, bounds.width), height: size.height))
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
    }
}

// MARK: - The question card

/// A Suaal question card: cream front, category and stars on top, answers
/// below, then the explanation with its source.
struct QuestionCard: View {
    let question: Question
    let picked: Int?
    let onPick: (Int) -> Void

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: Radius.lg, style: .continuous)
        VStack(spacing: Space.md) {
            HStack {
                Txt(question.category, .label, color: Palette.goldDeep)
                Spacer()
                HStack(spacing: 3) {
                    ForEach(0..<3, id: \.self) { i in
                        Image(systemName: i < question.stars ? "star.fill" : "star")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundStyle(Palette.gold)
                    }
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("Difficulty \(question.stars) of 3")
            }
            Txt(question.text, .question, align: .center)
                .frame(maxWidth: .infinity)
            VStack(spacing: Space.xs) {
                ForEach(Array(question.options.enumerated()), id: \.offset) { index, option in
                    AnswerRow(text: option, state: state(index)) {
                        guard picked == nil else { return }
                        if index == question.answer { Haptic.good() } else { Haptic.bad() }
                        onPick(index)
                    }
                }
            }
            if let picked {
                VStack(alignment: .leading, spacing: 6) {
                    Txt(picked == question.answer ? "Correct" : "Not quite. It's \(question.options[question.answer]).", .bodyStrong, color: picked == question.answer ? Palette.right : Palette.wrong)
                    Txt(question.why, .body)
                    SourceLine(text: question.source)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .transition(.opacity.combined(with: .move(edge: .bottom)))
            }
        }
        .padding(Space.lg)
        .background(Palette.cream, in: shape)
        .overlay(shape.inset(by: 6).strokeBorder(Palette.gold.opacity(0.55), lineWidth: 1))
        .overlay(shape.strokeBorder(Palette.gold, lineWidth: 2))
        .animation(.spring(duration: 0.4), value: picked)
    }

    private func state(_ index: Int) -> AnswerRow.Mark {
        guard let picked else { return .open }
        if index == question.answer { return .right }
        return index == picked ? .wrong : .faded
    }
}

struct AnswerRow: View {
    enum Mark { case open, right, wrong, faded }

    let text: String
    let state: Mark
    let action: () -> Void

    private var fill: Color {
        switch state {
        case .open, .faded: return Palette.card
        case .right: return Palette.rightSoft
        case .wrong: return Palette.wrongSoft
        }
    }

    private var edge: Color {
        switch state {
        case .open, .faded: return Palette.line
        case .right: return Palette.right
        case .wrong: return Palette.wrong
        }
    }

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: Radius.sm, style: .continuous)
        Button(action: action) {
            HStack {
                Txt(text, .bodyStrong)
                Spacer(minLength: Space.xs)
                if state == .right { Image(systemName: "checkmark.circle.fill").foregroundStyle(Palette.right) }
                if state == .wrong { Image(systemName: "xmark.circle.fill").foregroundStyle(Palette.wrong) }
            }
            .padding(.horizontal, Space.md)
            .frame(minHeight: 50)
            .background(fill, in: shape)
            .overlay(shape.strokeBorder(edge, lineWidth: state == .open || state == .faded ? 1 : 2))
            .opacity(state == .faded ? 0.5 : 1)
        }
        .buttonStyle(PressStyle())
        .accessibilityValue(state == .right ? "Correct answer" : (state == .wrong ? "Your answer, incorrect" : ""))
    }
}

/// A reference. Qur'an verses and numbered hadith open on quran.com and
/// sunnah.com, so anyone can check them.
struct SourceLine: View {
    let text: String

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(SourceRef.parse(text)) { ref in
                if let url = ref.url {
                    Link(destination: url) { row(ref.label, link: true) }
                        .accessibilityHint("Opens the source")
                } else {
                    row(ref.label, link: false)
                }
            }
        }
    }

    private func row(_ label: String, link: Bool) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 6) {
            Image(systemName: "book.closed.fill").font(.system(size: 12, weight: .bold))
            Text(verbatim: label).font(TextStyle.small.font).underline(link).fixedSize(horizontal: false, vertical: true)
            if link { Image(systemName: "arrow.up.right").font(.system(size: 10, weight: .bold)) }
        }
        .foregroundStyle(Palette.goldDeep)
        .padding(.vertical, 6)
    }
}

struct SourceRef: Identifiable {
    let id: Int
    let label: String
    let url: URL?

    private static let books: [(name: String, path: String)] = [
        ("Bukhari", "bukhari"), ("Muslim", "muslim"), ("Tirmidhi", "tirmidhi"),
        ("Abu Dawud", "abudawud"), ("Ibn Majah", "ibnmajah"),
    ]

    /// Splits "Qur'an 71:5-12; Bukhari 3340, 4712" into one row for each.
    static func parse(_ text: String) -> [SourceRef] {
        var out: [SourceRef] = []
        for piece in text.components(separatedBy: "; ") {
            if piece.hasPrefix("Qur'an ") {
                for verse in piece.dropFirst(7).components(separatedBy: ", ") {
                    let path = verse.replacingOccurrences(of: ":", with: "/")
                    out.append(SourceRef(id: out.count, label: "Qur'an \(verse)", url: URL(string: "https://quran.com/\(path)")))
                }
            } else if let book = books.first(where: { piece.hasPrefix($0.name + " ") }) {
                for number in piece.dropFirst(book.name.count + 1).components(separatedBy: ", ") {
                    let first = number.prefix { $0.isNumber }
                    let url = first.isEmpty ? nil : URL(string: "https://sunnah.com/\(book.path):\(first)")
                    out.append(SourceRef(id: out.count, label: first.isEmpty ? number : "\(book.name) \(number)", url: url))
                }
            } else {
                out.append(SourceRef(id: out.count, label: piece, url: nil))
            }
        }
        return out
    }
}

// MARK: - Celebration

/// Gold and green diamonds falling. Skipped when Reduce Motion is on.
struct Confetti: View {
    @State private var start = Date()
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        if !reduceMotion {
            TimelineView(.animation) { timeline in
                let t = timeline.date.timeIntervalSince(start)
                Canvas { ctx, size in
                    let pen = Pen(ctx: ctx)
                    let colors = [rgb(0xC9A24B), rgb(0x2C8C93), rgb(0xF6EBCF)]
                    for i in 0..<46 {
                        let n = Double(i)
                        let delay = wrap(n * 0.137, 0.9)
                        let age = t - delay
                        if age > 0 && age < 3.2 {
                            let speed = 170.0 + wrap(n * 41.0, 130.0)
                            let drift = sin(age * 3.0 + n) * 14.0
                            let x = wrap(n * 53.0, Double(size.width)) + drift
                            let y = age * speed - 20.0
                            let turn = cos(age * 6.0 + n)
                            pen.shape([0, -7, 6, 0, 0, 7, -6, 0], x, y, turn, 1.0, colors[i % 3], max(0, 1.0 - age / 3.2))
                        }
                    }
                }
            }
            .ignoresSafeArea()
            .allowsHitTesting(false)
            .accessibilityHidden(true)
        }
    }
}
