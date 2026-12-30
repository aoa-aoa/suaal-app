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
        words
            .foregroundStyle(color)
            .multilineTextAlignment(align)
            .fixedSize(horizontal: false, vertical: true)
    }

    private var words: Text {
        switch style {
        case .hero: return displayText(text, size: 36)
        case .title: return displayText(text, size: 28, relativeTo: .title)
        default: return Text(verbatim: text.glued).font(style.font)
        }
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

/// The main button.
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
                if let icon { Image(systemName: icon).iconSize(.body, .bold) }
                Text(verbatim: title).font(TextStyle.bodyStrong.font).multilineTextAlignment(.center)
            }
            .foregroundStyle(textColor)
            .padding(.horizontal, Space.md)
            .padding(.vertical, Space.xs)
            .frame(maxWidth: .infinity, minHeight: 56)
            .background(fill, in: shape)
            .overlay(shape.strokeBorder(tone == .light ? Palette.line : Color.clear, lineWidth: 1.5))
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
                    .iconSize(.title3)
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
    var color: Color = Lamp.amber
    var track: Color = Palette.line

    var body: some View {
        let part = min(1, max(0, value))
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(track)
                Capsule().fill(color).frame(width: geo.size.width * part)
            }
        }
        .frame(height: 7)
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
                .iconSize(.body, .bold)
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
/// The games use `camp`, which puts the page on a panel in the house.
struct Page<Content: View, Footer: View>: View {
    let title: String
    var camp: Bool = false
    @ViewBuilder var content: () -> Content
    @ViewBuilder var footer: () -> Footer
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: Space.sm) {
                if camp {
                    Button { dismiss() } label: {
                        Image(systemName: "xmark").iconSize(.title3).frame(minWidth: 44, minHeight: 44).contentShape(Rectangle())
                    }
                    .foregroundStyle(Lamp.cream)
                    .accessibilityLabel("Close")
                    .padding(.leading, -10)
                } else {
                    RoundButton(icon: "xmark", label: "Close") { dismiss() }
                }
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
                        .padding(.top, Space.xs)
                        .padding(.bottom, Space.xl)
                }
                .scrollIndicators(.hidden)
            } else {
                ScrollView {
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
                World.house.wall.ignoresSafeArea()
            } else {
                Palette.cream.ignoresSafeArea()
            }
        }
        // The page itself is always light. Only the clock and battery at the
        // top change, so that they show up on the red wall.
        .environment(\.colorScheme, .light)
        .preferredColorScheme(camp ? .dark : .light)
    }
}

extension View {
    /// Keeps a scrolling page from showing behind the clock.
    func solidTop(_ color: Color) -> some View {
        overlay(alignment: .top) { color.frame(height: 0.5).background(color.ignoresSafeArea(edges: .top)) }
    }

    /// Fades a scrolling page out at the top and bottom, so words are never cut
    /// off in a hard line.
    func softEdges(_ color: Color, height: CGFloat = 18) -> some View {
        overlay {
            VStack(spacing: 0) {
                LinearGradient(colors: [color, color.opacity(0)], startPoint: .top, endPoint: .bottom).frame(height: height)
                Spacer(minLength: 0)
                LinearGradient(colors: [color.opacity(0), color], startPoint: .top, endPoint: .bottom).frame(height: height)
            }
            .allowsHitTesting(false)
            .accessibilityHidden(true)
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
    var lineSpacing: CGFloat? = nil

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
                y += rowHeight + (lineSpacing ?? spacing)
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
                y += rowHeight + (lineSpacing ?? spacing)
                rowHeight = 0
            }
            view.place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(width: min(size.width, bounds.width), height: size.height))
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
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
