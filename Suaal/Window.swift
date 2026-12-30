import SwiftUI

// The Lit Window. Every story is a window with its own painting and colours.
// Finishing the story lights it. No picture shows a person.

// MARK: - Colours

/// The two colours of a story's wall. Its page colours are mixed from them.
struct World: Equatable {
    let wallHex: UInt32
    let frameHex: UInt32

    var wall: Color { Color(hex: wallHex) }
    var frame: Color { Color(hex: frameHex) }

    static let house = World(wallHex: 0x8F3B2C, frameHex: 0x6B281E)     // family games
    static let dusk = World(wallHex: 0x34506B, frameHex: 0x233A50)      // the offer
    static let plain = World(wallHex: 0x4A3B34, frameHex: 0x30251F)     // a new story with no colours yet

    private static let table: [String: World] = [
        "nuh": World(wallHex: 0x2C4A47, frameHex: 0x1C3231),
        "ibrahim": World(wallHex: 0x7C1F18, frameHex: 0x53120E),
        "musa": World(wallHex: 0x0E5C5E, frameHex: 0x083E40),
        "isa": World(wallHex: 0x505A24, frameHex: 0x373F16),
        "revelation": World(wallHex: 0x4C3164, frameHex: 0x321E45),
        "hijrah": World(wallHex: 0x7A4A1C, frameHex: 0x54310F),
        "badr": World(wallHex: 0x4A4655, frameHex: 0x302D3A),
        "trench": World(wallHex: 0x33485A, frameHex: 0x20303D),
        "yusuf": World(wallHex: 0x4B1130, frameHex: 0x310A1F),
        "yunus": World(wallHex: 0x124A68, frameHex: 0x0B3147),
        // These have patterned glass in place of a painting.
        "abubakr": World(wallHex: 0x1F4F3F, frameHex: 0x14342A),
        "umar": World(wallHex: 0x6A2A2A, frameHex: 0x461C1C),
        "uthman": World(wallHex: 0x2F4672, frameHex: 0x1F2E4B),
        "ali": World(wallHex: 0x5C4413, frameHex: 0x3D2D0D),
        "talhah": World(wallHex: 0x3F2F63, frameHex: 0x2A1F41),
        "zubayr": World(wallHex: 0x14565C, frameHex: 0x0D393D),
        "abdurrahman": World(wallHex: 0x6B3A1A, frameHex: 0x472611),
        "sad": World(wallHex: 0x35521F, frameHex: 0x233614),
        "said": World(wallHex: 0x5B1F45, frameHex: 0x3C142E),
        "abuubaydah": World(wallHex: 0x264E66, frameHex: 0x193343),
        "anas": World(wallHex: 0x6B2B1B, frameHex: 0x471C12),
        "bilal": World(wallHex: 0x3B3B6E, frameHex: 0x272749),
        "khadijah": World(wallHex: 0x6A2740, frameHex: 0x461A2A),
        "adam": World(wallHex: 0x3D5426, frameHex: 0x283719),
        "sulayman": World(wallHex: 0x6A4A12, frameHex: 0x46310C),
        "aisha": World(wallHex: 0x5A2A5E, frameHex: 0x3B1C3E),
        "fatimah": World(wallHex: 0x1E5A4E, frameHex: 0x143B33),
        "musab": World(wallHex: 0x2B4B7A, frameHex: 0x1C3251),
        "sadmuadh": World(wallHex: 0x6B3320, frameHex: 0x472215),
        "tawhid": World(wallHex: 0x1D3F66, frameHex: 0x132A43),
        "jibrilhadith": World(wallHex: 0x4F4A16, frameHex: 0x34310F),
        "sunnah": World(wallHex: 0x17553A, frameHex: 0x0F3826),
    ]

    static func of(_ chapter: Chapter) -> World { of(id: chapter.id) }
    static func of(id: String) -> World { table[id] ?? plain }

    func paper(dark: Bool = false) -> Paper {
        if dark {
            return Paper(
                page: Color(hex: mix(frameHex, 0x000000, 0.30)), card: Color(hex: mix(frameHex, 0xFFFFFF, 0.06)),
                ink: Color(hex: mix(wallHex, 0xFFFFFF, 0.90)), sub: Color(hex: mix(wallHex, 0xFFFFFF, 0.66)),
                line: Color(hex: mix(frameHex, 0xFFFFFF, 0.28)), link: Color(hex: mix(wallHex, 0xFFFFFF, 0.66)),
                mark: Lamp.glow, button: Color(hex: mix(wallHex, 0xFFFFFF, 0.90)), buttonText: Color(hex: mix(frameHex, 0x000000, 0.30)),
                wrong: Color(hex: 0xF2A593)
            )
        }
        return Paper(
            page: Color(hex: mix(wallHex, 0xFBFBF3, 0.92)), card: .white,
            ink: Color(hex: mix(wallHex, 0x000000, 0.62)), sub: Color(hex: mix(wallHex, 0x55605C, 0.45)),
            line: Color(hex: mix(wallHex, 0xF2F2EA, 0.74)), link: wall,
            mark: Color(hex: 0x9E6B00), button: wall, buttonText: Lamp.cream,
            wrong: Color(hex: 0x8A3324)
        )
    }

    fileprivate func mix(_ a: UInt32, _ b: UInt32, _ part: Double) -> UInt32 {
        func channel(_ shift: UInt32) -> UInt32 {
            let from = Double((a >> shift) & 0xFF)
            let to = Double((b >> shift) & 0xFF)
            return UInt32((from + (to - from) * part).rounded()) << shift
        }
        return channel(16) | channel(8) | channel(0)
    }
}

/// The colours of a page of words.
struct Paper {
    let page, card, ink, sub, line, link, mark, button, buttonText, wrong: Color

    /// The pale wall behind Stories, the daily question and settings.
    static let wall = Paper(
        page: Palette.cream, card: .white, ink: Palette.ink, sub: Palette.muted, line: Palette.line,
        link: Color(hex: 0x34506B), mark: Color(hex: 0x9E6B00), button: Color(hex: 0x34506B), buttonText: Lamp.cream,
        wrong: Color(hex: 0x8A3324)
    )
}

/// Lamp yellow is only for the one thing to do next, and for what's lit.
enum Lamp {
    static let glow = Color(hex: 0xF6C646)
    static let amber = Color(hex: 0xD3920F)     // a lit frame on the pale wall
    static let ink = Color(hex: 0x1C2B22)
    static let cream = Color(hex: 0xFFFBEF)
}

// MARK: - Shapes

/// The pointed arch. A wide one keeps its shoulders low instead of stretching.
/// `open` leaves out the bottom edge, where the sill goes.
struct WindowShape: Shape {
    var open = false

    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        func at(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: rect.minX + x, y: rect.minY + y) }
        var path = Path()
        path.move(to: at(0, h))
        if w > h * 1.15 {
            let k = min(1, h / 150)
            path.addLine(to: at(0, 70 * k))
            path.addCurve(to: at(48 * k, 29 * k), control1: at(0, 42 * k), control2: at(20 * k, 34 * k))
            path.addCurve(to: at(w / 2, 0), control1: at(w * 0.29, 20 * k), control2: at(w * 0.43, 12 * k))
            path.addCurve(to: at(w - 48 * k, 29 * k), control1: at(w * 0.57, 12 * k), control2: at(w * 0.71, 20 * k))
            path.addCurve(to: at(w, 70 * k), control1: at(w - 20 * k, 34 * k), control2: at(w, 42 * k))
        } else {
            path.addLine(to: at(0, 0.34 * h))
            path.addCurve(to: at(w / 2, 0), control1: at(0, 0.17 * h), control2: at(0.27 * w, 0.09 * h))
            path.addCurve(to: at(w, 0.34 * h), control1: at(0.73 * w, 0.09 * h), control2: at(w, 0.17 * h))
        }
        path.addLine(to: at(w, h))
        if !open { path.closeSubpath() }
        return path
    }
}

// MARK: - Paintings

/// A painting cropped so its subject sits in the middle of the window. A story
/// with no painting has patterned glass in its own colours.
struct Painting: View {
    let name: String?

    private static let crops: [String: (y: CGFloat, zoom: CGFloat, on: UnitPoint)] = [
        "nuh": (0.45, 1.3, UnitPoint(x: 0.47, y: 0.48)),
        "nuh-rest": (0.55, 1, .center),
        "ibrahim": (0.5, 1.35, UnitPoint(x: 0.5, y: 0.56)),
        "musa": (0.6, 1, .center),
        "isa": (0.5, 1.35, UnitPoint(x: 0.52, y: 0.64)),
        "revelation": (0.5, 1.25, UnitPoint(x: 0.62, y: 0.62)),
        "hijrah": (0.58, 1, .center),
        "yusuf": (0.5, 1.3, .center),
        "family": (0.62, 1, .center),
    ]

    static func exists(_ id: String) -> Bool {
        ["nuh", "ibrahim", "musa", "isa", "revelation", "hijrah", "badr", "trench", "yusuf", "yunus"].contains(id)
    }

    /// Nuh has a second, calm painting for when the story is finished.
    static func name(for chapter: Chapter, lit: Bool) -> String? {
        if chapter.id == "nuh" && lit { return "nuh-rest" }
        return exists(chapter.id) ? chapter.id : "glass-\(chapter.id)\(lit ? "-lit" : "")"
    }

    var body: some View {
        GeometryReader { geo in
            if let name, name.hasPrefix("glass-") {
                let parts = name.split(separator: "-")
                Glass(id: String(parts[1]), lit: parts.count > 2)
            } else if let name {
                let crop = Self.crops[name] ?? (0.5, 1, .center)
                let width = max(geo.size.width, geo.size.height * 2 / 3)
                let height = width * 1.5
                Image("art-\(name)")
                    .resizable()
                    .frame(width: width, height: height)
                    .position(x: geo.size.width / 2, y: (geo.size.height - height) * crop.y + height / 2)
                    .scaleEffect(crop.zoom, anchor: crop.on)
            } else {
                LinearGradient(
                    stops: [.init(color: Color(hex: 0x5E6F7C), location: 0), .init(color: Color(hex: 0xC79A7B), location: 0.7), .init(color: Color(hex: 0xE2BE8F), location: 1)],
                    startPoint: .top, endPoint: .bottom
                )
            }
        }
        .clipped()
        .accessibilityHidden(true)
    }
}

/// Coloured glass set in a pattern of octagons and eight-pointed stars. Each
/// story has its own colours, and one of six layouts.
struct Glass: View {
    let id: String
    let lit: Bool

    private var layout: Int { (Library.chapters.firstIndex { $0.id == id } ?? 0) % 6 }

    var body: some View {
        let world = World.of(id: id)
        let deep = Color(hex: world.mix(world.wallHex, 0xFFFFFF, lit ? 0.22 : 0.10))
        let mid = Color(hex: world.mix(world.wallHex, 0xFFF3DA, lit ? 0.48 : 0.34))
        let pale = Color(hex: world.mix(world.wallHex, 0xFFF3DA, lit ? 0.80 : 0.64))
        let honey = Color(hex: lit ? 0xF6C646 : 0xCF9A45)
        let lead = Color(hex: world.mix(world.wallHex, 0x000000, 0.30)).opacity(0.85)
        Canvas { context, size in
            context.fill(Path(CGRect(origin: .zero, size: size)), with: .color(deep))
            let small = min(size.width, size.height)
            let line = StrokeStyle(lineWidth: max(0.8, small * 0.009), lineJoin: .round)
            func draw(_ path: Path, _ color: Color, in context: GraphicsContext) {
                context.fill(path, with: .color(color))
                context.stroke(path, with: .color(lead), style: line)
            }
            let heart = CGPoint(x: size.width / 2, y: size.height * 0.56)
            switch layout {
            case 0, 3:
                // One large star, opening outwards from the middle.
                let points = layout == 0 ? 16 : 12
                let reach = small * (layout == 0 ? 0.24 : 0.30)
                for ring in stride(from: 6, through: 1, by: -1) {
                    let turn = ring.isMultiple(of: 2) ? 0 : Double.pi / Double(points)
                    draw(Self.star(heart, reach * CGFloat(ring), points: points, inner: layout == 0 ? 0.80 : 0.70, turn: turn), [honey, deep, mid, pale, deep, mid][ring - 1], in: context)
                }
                draw(Self.star(heart, reach * 0.62, points: 8, inner: 0.765), pale, in: context)
            case 4:
                // Eight-pointed stars, one inside another.
                let reach = small * 0.17
                for ring in stride(from: 9, through: 1, by: -1) {
                    let turn = ring.isMultiple(of: 2) ? 0 : Double.pi / 8
                    draw(Self.star(heart, reach * CGFloat(ring), points: 8, inner: 0.765, turn: turn), [honey, mid, pale, deep, mid, deep, pale, mid, deep][ring - 1], in: context)
                }
            default:
                let tile = small / [1: 1.9, 2: 2.3, 5: 1.25][layout, default: 2]
                var turned = context
                turned.translateBy(x: heart.x, y: heart.y)
                if layout == 2 { turned.rotate(by: .degrees(45)) }
                let count = Int((max(size.width, size.height) / tile).rounded(.up)) + 1
                for row in -count...count {
                    for column in -count...count {
                        let middle = CGPoint(x: CGFloat(column) * tile, y: CGFloat(row) * tile)
                        let other = (row + column).isMultiple(of: 2)
                        draw(Self.octagon(middle, tile / 2), other ? mid : deep, in: turned)
                        draw(Self.star(middle, tile * 0.44, points: 8, inner: 0.765), other ? pale : mid, in: turned)
                        if layout == 5 {
                            draw(Self.star(middle, tile * 0.30, points: 8, inner: 0.765, turn: .pi / 8), other ? deep : pale, in: turned)
                            draw(Self.star(middle, tile * 0.17, points: 8, inner: 0.765), honey, in: turned)
                        } else {
                            draw(Self.octagon(middle, tile * 0.17), other ? honey : pale, in: turned)
                        }
                    }
                }
            }
            // Daylight from above, or the lamp from behind.
            let glow = Gradient(colors: lit
                ? [Color(hex: 0xFFE9A8).opacity(0.55), Color(hex: 0xFFE9A8).opacity(0)]
                : [Color.black.opacity(0), Color.black.opacity(0.28)])
            context.fill(
                Path(CGRect(origin: .zero, size: size)),
                with: .radialGradient(glow, center: CGPoint(x: size.width / 2, y: size.height * (lit ? 0.56 : 0.3)), startRadius: 0, endRadius: max(size.width, size.height) * 0.75)
            )
        }
    }

    /// An octagon with flat sides facing its neighbours. The gaps between four are squares.
    private static func octagon(_ middle: CGPoint, _ half: CGFloat) -> Path {
        shape(middle, 8) { _ in half / cos(.pi / 8) } angle: { Double($0) * .pi / 4 + .pi / 8 }
    }

    private static func star(_ middle: CGPoint, _ radius: CGFloat, points: Int, inner: CGFloat, turn: Double = 0) -> Path {
        shape(middle, points * 2) { $0.isMultiple(of: 2) ? radius : radius * inner } angle: { Double($0) * .pi / Double(points) + turn }
    }

    private static func shape(_ middle: CGPoint, _ corners: Int, radius: (Int) -> CGFloat, angle: (Int) -> Double) -> Path {
        var path = Path()
        path.addLines((0..<corners).map { CGPoint(x: middle.x + radius($0) * cos(angle($0)), y: middle.y + radius($0) * sin(angle($0))) })
        path.closeSubpath()
        return path
    }
}

/// A painting in its frame, with a sill underneath.
struct StoryWindow: View {
    let art: String?
    var frame: Color
    var thickness: CGFloat = 11
    var sill: Color? = nil
    var sillHeight: CGFloat = 12
    var overhang: CGFloat = 12

    var body: some View {
        VStack(spacing: 0) {
            Painting(name: art)
                .clipShape(WindowShape())
                .overlay {
                    WindowShape(open: true)
                        .stroke(frame, lineWidth: thickness * 2)
                        .clipShape(WindowShape())
                }
            RoundedRectangle(cornerRadius: 3)
                .fill(sill ?? frame)
                .frame(height: sillHeight)
                .padding(.horizontal, -overhang)
        }
        .accessibilityHidden(true)
    }
}

/// The little window used as a marker, for progress and in the tab bar.
struct MiniWindow: Shape {
    func path(in rect: CGRect) -> Path {
        let x = rect.width / 16
        let y = rect.height / 20
        func at(_ px: CGFloat, _ py: CGFloat) -> CGPoint { CGPoint(x: rect.minX + px * x, y: rect.minY + py * y) }
        var path = Path()
        path.move(to: at(0, 20))
        path.addLine(to: at(0, 7.5))
        path.addCurve(to: at(8, 0), control1: at(0, 4), control2: at(4.3, 2.3))
        path.addCurve(to: at(16, 7.5), control1: at(11.7, 2.3), control2: at(16, 4))
        path.addLine(to: at(16, 20))
        path.closeSubpath()
        return path
    }
}

/// One little window for each chapter: lit when it's been read.
struct ChapterWindows: View {
    let read: [Bool]
    let now: Int?

    var body: some View {
        HStack(spacing: read.count > 8 ? 5 : 7) {
            ForEach(read.indices, id: \.self) { index in
                if read[index] {
                    MiniWindow().fill(Lamp.glow).frame(width: 15, height: 19)
                } else if index == now {
                    MiniWindow().stroke(Lamp.cream, lineWidth: 2.6).frame(width: 14, height: 18)
                } else {
                    MiniWindow().stroke(Color.white.opacity(0.5), lineWidth: 1.6).frame(width: 14, height: 18)
                }
            }
        }
        .accessibilityHidden(true)
    }
}

/// A small lit window, used on the back of cards and at the end of games.
struct LampWindow: View {
    var height: CGFloat = 110

    var body: some View {
        MiniWindow()
            .fill(Lamp.glow)
            .frame(width: height * 0.8, height: height)
            .overlay {
                MiniWindow()
                    .stroke(Lamp.ink.opacity(0.25), lineWidth: max(1.5, height * 0.02))
                    .padding(height * 0.1)
            }
            .shadow(color: Lamp.glow.opacity(0.45), radius: height * 0.12)
            .accessibilityHidden(true)
    }
}

// MARK: - Words

/// A title in the display face. It has no good ﷺ, so that comes from Amiri.
func displayText(_ words: String, size: CGFloat, relativeTo style: Font.TextStyle = .largeTitle) -> Text {
    let pieces = words.glued.components(separatedBy: "ﷺ")
    return pieces.indices.reduce(Text(verbatim: "")) { text, index in
        let piece = Text(verbatim: pieces[index]).font(.custom(FontName.display, size: size, relativeTo: style))
        guard index > 0 else { return text + piece }
        return text + Text(verbatim: "ﷺ").font(.custom(FontName.arabicRegular, size: size * 0.85, relativeTo: style)) + piece
    }
}

/// A story's name with its honorific beside it, or under it if there's no room.
struct StoryName: View {
    let chapter: Chapter
    var size: CGFloat
    var color: Color = Lamp.cream

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                name.lineLimit(1).fixedSize()
                honorific
            }
            VStack(alignment: .leading, spacing: 0) {
                name.fixedSize(horizontal: false, vertical: true)
                honorific
            }
        }
        .foregroundStyle(color)
        .accessibilityElement(children: .combine)
    }

    private var name: Text { displayText(chapter.title, size: size) }

    @ViewBuilder private var honorific: some View {
        if !chapter.honorific.isEmpty {
            Text(verbatim: chapter.honorific.glued)
                .font(.custom(FontName.arabicRegular, size: size * 0.46, relativeTo: .largeTitle))
                .opacity(0.9)
        }
    }
}

extension View {
    /// An icon that grows with the text, up to a size that still fits beside it.
    func iconSize(_ style: Font.TextStyle, _ weight: Font.Weight = .semibold, design: Font.Design = .default) -> some View {
        font(.system(style, design: design, weight: weight)).dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }
}

extension String {
    /// Keeps ﷺ on the same line as the name before it, and the words of an
    /// honorific together. Only where a line can break changes, never the words.
    var glued: String {
        replacingOccurrences(of: " ﷺ", with: "\u{00A0}ﷺ")
            .replacingOccurrences(of: "رضي الله ", with: "رضي\u{00A0}الله\u{00A0}")
            .replacingOccurrences(of: "عليه السلام", with: "عليه\u{00A0}السلام")
    }
}

/// "28 sec", "1 min 40" and so on.
func spokenLength(_ seconds: Double) -> String {
    let whole = Int(seconds.rounded())
    if whole < 60 { return "\(whole) sec" }
    return whole % 60 == 0 ? "\(whole / 60) min" : "\(whole / 60) min \(whole % 60) sec"
}

func clock(_ seconds: Double) -> String {
    let whole = Int(max(0, seconds).rounded(.down))
    return String(format: "%d:%02d", whole / 60, whole % 60)
}
