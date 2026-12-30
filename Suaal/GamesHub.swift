import SwiftUI

enum Game: String, CaseIterable, Identifiable {
    case imposter, headsUp, charades, guessWho, battle

    var id: String { rawValue }

    var title: String {
        switch self {
        case .imposter: return "Imposter"
        case .headsUp: return "Heads Up"
        case .charades: return "Charades & Draw"
        case .guessWho: return "Guess Who"
        case .battle: return "Online Battle"
        }
    }

    var line: String {
        switch self {
        case .imposter: return "Find who has a different name"
        case .headsUp: return "Friends give you clues"
        case .charades: return "Act it or draw it"
        case .guessWho: return "Find the Companion"
        case .battle: return "Fastest right answer wins"
        }
    }

    var players: String {
        switch self {
        case .imposter: return "3 to 10 players"
        case .headsUp: return "2 or more"
        case .charades: return "2 teams"
        case .guessWho: return "1 player"
        case .battle: return "1 v 1"
        }
    }

    /// One short line for each scene of the film.
    var steps: [String] {
        switch self {
        case .imposter: return ["Everyone gets the same name.", "One person's is different.", "Give a clue about yours.", "Vote for the odd one out."]
        case .headsUp: return ["Phone on your forehead.", "Friends give you clues.", "Got it? Tilt down.", "Stuck? Tilt up."]
        case .charades: return ["Only you see the word.", "Act it, without a sound.", "Or draw it.", "Your team guesses in time."]
        case .guessWho: return ["We pick a Companion.", "You ask yes or no.", "Names drop away.", "Guess who's left."]
        case .battle: return ["You both get one question.", "Faster means more points.", "Highest score wins."]
        }
    }
}

/// Everything to do with other people, in one warm house. Family Night first,
/// then the five games.
struct TogetherView: View {
    @Environment(Store.self) private var store
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var open: Game?
    @State private var family = false
    @State private var board = false
    @State private var offer: Offer?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                displayText("Together", size: 38).accessibilityAddTraits(.isHeader)
                StoryWindow(art: "family", frame: World.house.frame, thickness: 8, sill: Lamp.glow, sillHeight: 8, overhang: 9)
                    .frame(height: typeSize.isAccessibilitySize ? 130 : 160)
                    .padding(.top, 6)
                displayText("Family Night", size: 32).padding(.top, 14).accessibilityAddTraits(.isHeader)
                Text(verbatim: "A story, questions, charades and a chat. About 15 minutes, on one phone.")
                    .font(.system(.body))
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 2)
                WallButton("Set up tonight", icon: store.isFree ? "lock.fill" : nil, main: true) {
                    if store.isFree { offer = Offer(id: "Open Family Night and all five games") } else { family = true }
                }
                .padding(.top, 12)
                HStack(alignment: .firstTextBaseline) {
                    Text(verbatim: "Games").font(.system(.title3, weight: .bold)).accessibilityAddTraits(.isHeader)
                    Spacer()
                    if store.isFree { Label("Full version", systemImage: "lock.fill").font(.system(.subheadline)) }
                }
                .padding(.top, 18)
                .padding(.bottom, 8)
                ForEach(Game.allCases) { game in
                    WallRow(title: game.title, note: game.line, detail: game.players) { open = game }
                }
                WallRow(title: "Leaderboard", note: "Worldwide and with friends", detail: store.isFree ? "" : "\(store.data.points) points", locked: store.isFree) {
                    if store.isFree { offer = Offer(id: "Join the leaderboard, and start leagues with friends") } else { board = true }
                }
            }
            .padding(.horizontal, 24)
            .padding(.bottom, Space.xl)
            .frame(maxWidth: 640)
            .frame(maxWidth: .infinity)
        }
        .solidTop(World.house.wall)
        .foregroundStyle(Lamp.cream)
        .background(World.house.wall.ignoresSafeArea())
        .fullScreenCover(item: $open) { GameDoor(game: $0) }
        .fullScreenCover(isPresented: $family) { FamilyNightView() }
        .sheet(isPresented: $board) { LeaderboardView() }
        .offer($offer)
    }
}

/// What opens when a game is tapped: a little film of how it's played, then
/// the game itself. Anyone can watch the film.
struct GameDoor: View {
    let game: Game
    @Environment(Store.self) private var store
    @State private var playing = false
    @State private var offer: Offer?

    var body: some View {
        if playing {
            switch game {
            case .imposter: ImposterView().modifier(HouseRule(game: .imposter))
            case .headsUp: HeadsUpView().modifier(HouseRule(game: .headsUp))
            case .charades: CharadesView().modifier(HouseRule(game: .charades))
            case .guessWho: GuessWhoView().modifier(HouseRule(game: .guessWho))
            case .battle: BattleView()
            }
        } else {
            Page(title: game.title, camp: true) {
                TutorialFilm(game: game)
                Txt(game.players, .small, color: Palette.goldDeep, align: .center).frame(maxWidth: .infinity)
            } footer: {
                AppButton("Play", icon: store.isFree ? "lock.fill" : "play.fill") {
                    if store.isFree { offer = Offer(id: "Open \(game.title) and four more games") } else { playing = true }
                }
            }
            .offer($offer)
        }
    }
}

/// Loops through a few short scenes, with one line of words under each.
struct TutorialFilm: View {
    let game: Game
    @State private var start = Date()
    private static let sceneLength = 3.4

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Group {
            if reduceMotion {
                TimelineView(.periodic(from: start, by: Self.sceneLength)) { timeline in
                    frame(at: timeline.date)
                }
            } else {
                TimelineView(.animation(minimumInterval: 1.0 / 60)) { timeline in
                    frame(at: timeline.date)
                }
            }
        }
        .onAppear { start = Date() }
        .accessibilityRepresentation {
            Text(verbatim: "How to play. " + game.steps.joined(separator: " "))
        }
    }

    private func frame(at date: Date) -> some View {
        let elapsed = max(0, date.timeIntervalSince(start)) / Self.sceneLength
        // Periodic dates can fall a fraction of a millisecond before the boundary.
        let step = Int(reduceMotion ? elapsed.rounded() : elapsed) % game.steps.count
        // Each scene holds its final pose here, before props reset for the loop.
        let phase = reduceMotion ? 0.82 : elapsed - floor(elapsed)
        return VStack(spacing: Space.md) {
            TutorialArt(game: game, step: step, phase: phase)
                .aspectRatio(340.0 / 290.0, contentMode: .fit)
                .clipShape(RoundedRectangle(cornerRadius: Radius.md, style: .continuous))
            Txt(game.steps[step], .title, align: .center)
                .frame(maxWidth: .infinity, minHeight: 82, alignment: .top)
            HStack(spacing: Space.xs) {
                ForEach(game.steps.indices, id: \.self) { i in
                    Capsule()
                        .fill(i == step ? Lamp.amber : Palette.line)
                        .frame(width: i == step ? 26 : 9, height: 9)
                }
            }
        }
        .accessibilityHidden(true)
    }
}

/// Shows the house rule as soon as a game opens: every time for Charades &
/// Draw, and the first time for the others.
struct HouseRule: ViewModifier {
    let game: Game
    @Environment(Store.self) private var store
    @State private var showing = false

    func body(content: Content) -> some View {
        content
            .overlay {
                if showing {
                    ZStack {
                        Color.black.opacity(0.6).ignoresSafeArea()
                        ViewThatFits(in: .vertical) {
                            card
                            ScrollView { card }         // very large text on a small phone
                        }
                        .padding(Space.lg)
                        .frame(maxWidth: maxContentWidth)
                    }
                    .transition(.opacity)
                    .accessibilityAddTraits(.isModal)
                }
            }
            .onAppear { showing = game == .charades || !store.data.rulesSeen.contains(game.id) }
    }

    private var card: some View {
        CardBox(fill: Palette.cream) {
            Txt("Before you play", .title)
            Txt("Never act as, imitate or draw a prophet or a Companion. When their names come up, stick to true facts and speak with respect.", .body)
            AppButton("Got it") {
                if !store.data.rulesSeen.contains(game.id) { store.data.rulesSeen.append(game.id) }
                withAnimation(.easeOut(duration: 0.2)) { showing = false }
            }
        }
    }
}

/// Category chips shared by the games.
struct CategoryPicker: View {
    @Binding var picked: Set<GameCategory>

    var body: some View {
        Flow {
            ForEach(GameCategory.allCases) { category in
                Chip(label: category.title, selected: picked.contains(category)) {
                    if picked.contains(category) {
                        if picked.count > 1 { picked.remove(category) }
                    } else {
                        picked.insert(category)
                    }
                }
            }
        }
    }
}

/// Counts down from `seconds` and calls `onEnd` once.
struct CountdownRing: View {
    let seconds: Int
    let onEnd: () -> Void
    @State private var left: Int

    init(seconds: Int, onEnd: @escaping () -> Void) {
        self.seconds = seconds
        self.onEnd = onEnd
        _left = State(initialValue: seconds)
    }

    var body: some View {
        ZStack {
            Circle().stroke(Palette.line, lineWidth: 8)
            Circle()
                .trim(from: 0, to: CGFloat(left) / CGFloat(max(1, seconds)))
                .stroke(left <= 5 ? Palette.wrong : Lamp.amber, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(.linear(duration: 1), value: left)
            Text(verbatim: "\(left)")
                .font(.system(size: 24, weight: .bold))
                .monospacedDigit()
                .foregroundStyle(Palette.ink)
        }
        .frame(width: 74, height: 74)
        .keepsAwake()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(left) seconds left")
        .task {
            while left > 0 {
                try? await Task.sleep(for: .seconds(1))
                if Task.isCancelled { return }
                left -= 1
            }
            onEnd()
        }
    }
}
