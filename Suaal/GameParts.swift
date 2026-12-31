import SwiftUI

// What the games are built from: a wall in one colour, large plain words and
// one yellow button. The only pictures are story paintings, in their windows.

extension Game {
    var world: World {
        switch self {
        case .imposter: return World(wallHex: 0x4C3164, frameHex: 0x321E45)
        case .guessWho: return World(wallHex: 0x505A24, frameHex: 0x373F16)
        case .battle: return .dusk
        case .headsUp, .charades: return .house
        }
    }
}

/// A game's screen: a cross and a title, words that scroll if they need to,
/// and buttons that stay at the bottom.
struct GameScreen<Words: View, Buttons: View>: View {
    let title: String
    let world: World
    var progress: Double? = nil         // a bar in place of the title
    var detail: String = ""
    var centred = false
    var asks = false                    // the cross checks before ending a game
    @ViewBuilder var words: () -> Words
    @ViewBuilder var buttons: () -> Buttons
    @Environment(\.dismiss) private var dismiss
    @State private var leaving = false

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 10) {
                Button { if asks { leaving = true } else { dismiss() } } label: {
                    Image(systemName: "xmark").iconSize(.title3).frame(minWidth: 44, minHeight: 44).contentShape(Rectangle())
                }
                .accessibilityLabel(asks ? "End the game" : "Close")
                if let progress {
                    ProgressTrack(part: progress)
                } else {
                    Text(verbatim: title).font(.system(.body, weight: .semibold)).accessibilityAddTraits(.isHeader)
                    Spacer(minLength: 0)
                }
                if !detail.isEmpty {
                    Text(verbatim: detail).font(.system(.body, weight: .semibold)).monospacedDigit()
                }
            }
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            .padding(.leading, 14)
            .padding(.trailing, 24)
            .padding(.top, 4)
            GeometryReader { geo in
                ScrollView {
                    VStack(alignment: centred ? .center : .leading, spacing: 16) { words() }
                        .multilineTextAlignment(centred ? .center : .leading)
                        .padding(.horizontal, 24)
                        .padding(.vertical, Space.sm)
                        .frame(maxWidth: maxContentWidth, minHeight: geo.size.height, alignment: centred ? .center : .topLeading)
                        .frame(maxWidth: .infinity)
                }
                .scrollBounceBehavior(.basedOnSize)
                .scrollDismissesKeyboard(.interactively)
            }
            VStack(spacing: 10) { buttons() }
                .padding(.horizontal, 24)
                .padding(.vertical, Space.sm)
                .frame(maxWidth: maxContentWidth)
        }
        .foregroundStyle(Lamp.cream)
        .background(world.wall.ignoresSafeArea())
        .preferredColorScheme(.dark)
        .confirmationDialog("End this game?", isPresented: $leaving, titleVisibility: .visible) {
            Button("End the game", role: .destructive) { dismiss() }
            Button("Keep playing", role: .cancel) {}
        }
    }
}

struct ProgressTrack: View {
    let part: Double

    var body: some View {
        GeometryReader { geo in
            Capsule().fill(Color.white.opacity(0.22))
            Capsule().fill(Lamp.glow).frame(width: max(8, geo.size.width * min(1, max(0, part))))
        }
        .frame(height: 8)
        .animation(.easeOut(duration: 0.3), value: part)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Progress")
        .accessibilityValue("\(Int((part * 100).rounded())) percent")
    }
}

/// A choice on a game's wall. Yellow with a tick when it's on.
struct GameChip: View {
    let label: String
    let on: Bool
    let world: World
    let action: () -> Void

    var body: some View {
        Button {
            Haptic.tap()
            action()
        } label: {
            HStack(spacing: 7) {
                if on { Image(systemName: "checkmark").iconSize(.subheadline, .bold) }
                Text(verbatim: label).font(.system(.callout, weight: .semibold)).multilineTextAlignment(.leading)
            }
            .foregroundStyle(on ? Lamp.ink : Lamp.cream)
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .frame(minHeight: 46)
            .background(on ? Lamp.glow : world.frame, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
        .buttonStyle(PressStyle())
        .accessibilityAddTraits(on ? .isSelected : [])
    }
}

/// The word packs shared by Imposter and Heads Up. One always stays on.
struct CategoryPicker: View {
    @Binding var picked: Set<GameCategory>
    let world: World

    var body: some View {
        Flow {
            ForEach(GameCategory.allCases) { category in
                GameChip(label: category.title, on: picked.contains(category), world: world) {
                    if !picked.contains(category) {
                        picked.insert(category)
                    } else if picked.count > 1 {
                        picked.remove(category)
                    }
                }
            }
        }
    }
}

func gameHeading(_ words: String) -> some View {
    Text(verbatim: words).font(.system(.title3, weight: .semibold)).accessibilityAddTraits(.isHeader).padding(.top, 6)
}

/// One word, as large as it can be without splitting it.
struct BigWord: View {
    let word: String
    var largest: CGFloat = 170

    var body: some View {
        GeometryReader { geo in
            Text(verbatim: word)
                .font(.custom(FontName.display, fixedSize: Self.size(word, in: geo.size, largest: largest)))
                .multilineTextAlignment(.center)
                .frame(width: geo.size.width, height: geo.size.height)
        }
    }

    static func size(_ word: String, in space: CGSize, largest: CGFloat) -> CGFloat {
        for size in stride(from: largest, through: 28, by: -6) {
            guard let font = UIFont(name: FontName.display, size: size) else { return 64 }
            let look: [NSAttributedString.Key: Any] = [.font: font]
            let longest = word.split(separator: " ").map { (String($0) as NSString).size(withAttributes: look).width }.max() ?? 0
            let whole = (word as NSString).boundingRect(
                with: CGSize(width: space.width * 0.97, height: .greatestFiniteMagnitude),
                options: [.usesLineFragmentOrigin, .usesFontLeading], attributes: look, context: nil
            )
            if longest <= space.width * 0.95 && whole.height <= space.height { return size }
        }
        return 28
    }
}

/// Counts down by the real time, and calls `onEnd` once.
struct GameClock<Face: View>: View {
    let seconds: Int
    let onEnd: () -> Void
    @ViewBuilder let face: (Int) -> Face
    @State private var left: Int

    init(seconds: Int, onEnd: @escaping () -> Void, @ViewBuilder face: @escaping (Int) -> Face) {
        self.seconds = seconds
        self.onEnd = onEnd
        self.face = face
        _left = State(initialValue: seconds)
    }

    var body: some View {
        face(left)
            .monospacedDigit()
            .keepsAwake()
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("\(left) seconds left")
            .accessibilityAddTraits(.updatesFrequently)
            .task {
                let end = Date().addingTimeInterval(Double(seconds))
                while !Task.isCancelled {
                    left = max(0, Int(end.timeIntervalSinceNow.rounded(.up)))
                    if left == 0 { return onEnd() }
                    try? await Task.sleep(for: .milliseconds(200))
                }
            }
    }
}
