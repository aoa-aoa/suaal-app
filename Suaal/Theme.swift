import SwiftUI

/// Suaal design tokens, the brand gold on a blue-green night. Screens only use these.
enum Palette {
    static let green = Color(hex: 0x0D3F47)        // deep blue-green
    static let greenMid = Color(hex: 0x1B626B)
    static let greenSoft = Color(hex: 0xE1EFF0)
    static let night = Color(hex: 0x05202B)
    static let gold = Color(hex: 0xC9A24B)
    static let goldDeep = Color(hex: 0x86651C)     // gold text on light backgrounds
    static let goldSoft = Color(hex: 0xF6EBCF)
    static let cream = Color(hex: 0xF4F8F8)
    static let card = Color.white
    static let ink = Color(hex: 0x0F2A32)
    static let muted = Color(hex: 0x516A71)
    static let line = Color(hex: 0xDCE7E8)
    static let right = Color(hex: 0x1E7A4F)
    static let rightSoft = Color(hex: 0xDDF1E6)
    static let wrong = Color(hex: 0xB4442F)
    static let wrongSoft = Color(hex: 0xF9E4DE)
    static let white = Color.white
}

extension Color {
    init(hex: UInt32, opacity: Double = 1) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255,
            opacity: opacity
        )
    }
}

enum FontName {
    static let label = "JosefinSans-Bold"
    static let serif = "CormorantGaramond-SemiBold"
    static let serifBold = "CormorantGaramond-Bold"
    static let arabic = "Amiri-Bold"
}

/// The type scale. Labels are Josefin Sans, questions and stories are
/// Cormorant Garamond, everything else is the rounded system font.
enum TextStyle {
    case hero, title, heading, question, story, body, bodyStrong, small, label, arabic, arabicSmall

    var font: Font {
        switch self {
        case .hero: return .custom(FontName.serifBold, size: 40, relativeTo: .largeTitle)
        case .title: return .custom(FontName.serifBold, size: 31, relativeTo: .title)
        case .heading: return .system(.title3, design: .rounded, weight: .bold)
        case .question: return .custom(FontName.serifBold, size: 27, relativeTo: .title2)
        case .story: return .custom(FontName.serif, size: 22, relativeTo: .body)
        case .body: return .system(.body, design: .rounded)
        case .bodyStrong: return .system(.body, design: .rounded, weight: .bold)
        case .small: return .system(.subheadline, design: .rounded, weight: .medium)
        case .label: return .custom(FontName.label, size: 13, relativeTo: .caption)
        case .arabic: return .custom(FontName.arabic, size: 28, relativeTo: .title)
        case .arabicSmall: return .custom(FontName.arabic, size: 21, relativeTo: .title3)
        }
    }

    var tracking: CGFloat { self == .label ? 1.8 : 0 }
}

enum Space {
    static let xs: CGFloat = 8
    static let sm: CGFloat = 12
    static let md: CGFloat = 16
    static let lg: CGFloat = 20
    static let xl: CGFloat = 28
    static let xxl: CGFloat = 40
}

enum Radius {
    static let sm: CGFloat = 12
    static let md: CGFloat = 18
    static let lg: CGFloat = 26
}

/// Content never stretches wider than this on iPad.
let maxContentWidth: CGFloat = 560

/// Each unit has its own pair of colours on the path, in its chapters and on
/// its cards.
struct UnitLook {
    let fill: Color         // banner, node and card background
    let edge: Color         // the darker edge under a node
    let accent: Color       // icons
    let title: Color
    let detail: Color

    static func of(_ unit: LearnUnit) -> UnitLook {
        switch unit.id {
        case "prophets":    // blue and gold
            return UnitLook(fill: Color(hex: 0x1D4E89), edge: Color(hex: 0x12345E), accent: Color(hex: 0xF2C14E), title: Palette.white, detail: Color(hex: 0xF7DE9C))
        case "seerah":      // red and gold
            return UnitLook(fill: Color(hex: 0x8E2A35), edge: Color(hex: 0x5E1820), accent: Color(hex: 0xE9C46A), title: Palette.white, detail: Color(hex: 0xF6DDA6))
        case "ten":         // white and gold
            return UnitLook(fill: Color(hex: 0xFFFFFF), edge: Color(hex: 0xC9D3D4), accent: Color(hex: 0xA87C22), title: Palette.ink, detail: Palette.goldDeep)
        case "kings":       // purple and gold
            return UnitLook(fill: Color(hex: 0x4A3A86), edge: Color(hex: 0x2F2459), accent: Color(hex: 0xF2C14E), title: Palette.white, detail: Color(hex: 0xF7DE9C))
        case "loved":       // green and gold
            return UnitLook(fill: Color(hex: 0x2C6E49), edge: Color(hex: 0x1A462E), accent: Color(hex: 0xF0CC74), title: Palette.white, detail: Color(hex: 0xF6DDA6))
        case "belief":      // midnight and gold
            return UnitLook(fill: Color(hex: 0x14213D), edge: Color(hex: 0x0A1122), accent: Color(hex: 0xF2C14E), title: Palette.white, detail: Color(hex: 0xF7DE9C))
        default:            // teal and gold
            return UnitLook(fill: Color(hex: 0x14706B), edge: Color(hex: 0x0B4744), accent: Color(hex: 0xE9C46A), title: Palette.white, detail: Color(hex: 0xF6DDA6))
        }
    }

    static func of(_ chapter: Chapter) -> UnitLook {
        of(Library.unit(of: chapter) ?? Library.units[0])
    }
}
