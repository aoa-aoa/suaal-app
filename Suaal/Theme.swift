import SwiftUI

/// Suaal design tokens for the pale wall that settings and the older screens
/// sit on. A story's own colours are in `World`.
enum Palette {
    static let green = Color(hex: 0x1C3231)        // deep slate green, for dark buttons and cards
    static let greenMid = Color(hex: 0x2C4A47)
    static let greenSoft = Color(hex: 0xE3E7DE)
    static let night = Color(hex: 0x1C2B22)        // words on lamp yellow
    static let gold = Color(hex: 0xF6C646)         // lamp yellow
    static let goldDeep = Color(hex: 0x7A5200)     // amber words on light backgrounds
    static let goldSoft = Color(hex: 0xFBEFCB)
    static let cream = Color(hex: 0xE9E4DA)
    static let card = Color.white
    static let ink = Color(hex: 0x1D2524)
    static let muted = Color(hex: 0x545D5A)
    static let line = Color(hex: 0xCFC9BC)
    static let right = Color(hex: 0x1E6B47)
    static let rightSoft = Color(hex: 0xDDF1E6)
    static let wrong = Color(hex: 0xA13B28)
    static let wrongSoft = Color(hex: 0xF9E4DE)
    static let white = Color(hex: 0xFFFBEF)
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
    static let display = "Rakkas-Regular"
    static let arabic = "Amiri-Bold"
    static let arabicRegular = "Amiri-Regular"
}

/// The type scale. Titles are Rakkas, questions and stories are New York, and
/// everything you press is the system font.
enum TextStyle {
    case hero, title, heading, question, story, body, bodyStrong, small, label, arabic, arabicSmall

    var font: Font {
        switch self {
        case .hero: return .custom(FontName.display, size: 36, relativeTo: .largeTitle)
        case .title: return .custom(FontName.display, size: 28, relativeTo: .title)
        case .heading: return .system(.title3, weight: .semibold)
        case .question: return .system(.title3, design: .serif, weight: .semibold)
        case .story: return .system(.title3, design: .serif)
        case .body: return .system(.body)
        case .bodyStrong: return .system(.body, weight: .semibold)
        case .small: return .system(.subheadline, weight: .medium)
        case .label: return .system(.footnote, weight: .semibold)
        case .arabic: return .custom(FontName.arabic, size: 28, relativeTo: .title)
        case .arabicSmall: return .custom(FontName.arabicRegular, size: 21, relativeTo: .title3)
        }
    }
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
    static let md: CGFloat = 16
    static let lg: CGFloat = 20
}

/// Content never stretches wider than this on iPad.
let maxContentWidth: CGFloat = 560
