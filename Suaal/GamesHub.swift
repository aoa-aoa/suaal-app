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

    var detail: String {
        switch self {
        case .imposter: return "One player has a different name, and doesn't know it"
        case .headsUp: return "Phone on your forehead, friends give clues"
        case .charades: return "Act it or draw it against the clock"
        case .guessWho: return "Ask clever questions, find the Companion"
        case .battle: return "Five questions, fastest correct answer wins"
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

    var icon: String {
        switch self {
        case .imposter: return "person.fill.xmark"
        case .headsUp: return "iphone"
        case .charades: return "theatermasks.fill"
        case .guessWho: return "person.fill.questionmark"
        case .battle: return "bolt.fill"
        }
    }
}

struct GamesView: View {
    @Environment(Store.self) private var store
    @State private var open: Game?
    @State private var family = false
    @State private var offer: Offer?

    var body: some View {
        ZStack {
            CampView().ignoresSafeArea()
            ScrollView {
                VStack(alignment: .leading, spacing: Space.sm) {
                    Txt("Games", .hero, color: Palette.white)
                        .shadow(color: Palette.night, radius: 8)
                        .padding(.bottom, 190)
                    familyBox
                    ForEach(Game.allCases) { game in
                        Button { open = game } label: { GameRow(game: game, locked: store.isFree) }
                            .buttonStyle(PressStyle())
                    }
                }
                .frame(maxWidth: maxContentWidth)
                .frame(maxWidth: .infinity)
                .padding(Space.lg)
            }
            .scrollIndicators(.hidden)
            .fadedEdges()
        }
        .fullScreenCover(item: $open) { GameDoor(game: $0) }
        .fullScreenCover(isPresented: $family) { FamilyNightView() }
        .offer($offer)
    }

    private var familyBox: some View {
        Button {
            if store.isFree { offer = Offer(id: "Family Night: a story, some questions and a game, all run for you.") } else { family = true }
        } label: {
            HStack(spacing: Space.md) {
                IconBadge(icon: "flame.fill", size: 54, fill: Palette.night, tint: Palette.gold)
                VStack(alignment: .leading, spacing: 2) {
                    Txt("Family Night", .title, color: Palette.night)
                    Txt("15 minutes, run for you: a story, questions and a round of charades", .small, color: Palette.night)
                }
                Spacer(minLength: 0)
                if store.isFree { Image(systemName: "lock.fill").foregroundStyle(Palette.night) }
            }
            .padding(Space.lg)
            .background(Palette.gold, in: RoundedRectangle(cornerRadius: Radius.lg, style: .continuous))
        }
        .buttonStyle(PressStyle())
    }
}

struct GameRow: View {
    let game: Game
    let locked: Bool

    var body: some View {
        HStack(alignment: .top, spacing: Space.md) {
            IconBadge(icon: game.icon, size: 54)
            VStack(alignment: .leading, spacing: 4) {
                Txt(game.title, .title)
                Txt(game.detail, .body, color: Palette.muted)
                Txt(game.players, .small, color: Palette.goldDeep)
            }
            Spacer(minLength: 0)
            if locked { Image(systemName: "lock.fill").font(.system(size: 15, weight: .bold)).foregroundStyle(Palette.gold) }
        }
        .padding(Space.lg)
        .background(Palette.card, in: RoundedRectangle(cornerRadius: Radius.lg, style: .continuous))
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
                    if store.isFree { offer = Offer(id: "Play \(game.title), and every other game.") } else { playing = true }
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

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 40.0)) { timeline in
            let age = timeline.date.timeIntervalSince(start)
            let step = Int(age / Self.sceneLength) % game.steps.count
            let into = age.truncatingRemainder(dividingBy: Self.sceneLength) / Self.sceneLength
            VStack(spacing: Space.md) {
                Canvas { ctx, size in
                    let k = Double(size.width) / 340
                    drawTutorial(game.rawValue, step, Pen(ctx: ctx).at(0, 0, k), into, age)
                }
                .aspectRatio(340.0 / 290.0, contentMode: .fit)
                .clipShape(RoundedRectangle(cornerRadius: Radius.md, style: .continuous))
                Txt(game.steps[step], .title, align: .center)
                    .frame(maxWidth: .infinity, minHeight: 82, alignment: .top)
                HStack(spacing: Space.xs) {
                    ForEach(game.steps.indices, id: \.self) { i in
                        Capsule()
                            .fill(i == step ? Palette.gold : Palette.line)
                            .frame(width: i == step ? 26 : 9, height: 9)
                    }
                }
                .accessibilityHidden(true)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("How to play. " + game.steps.joined(separator: " "))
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
                        Palette.night.opacity(0.6).ignoresSafeArea()
                        CardBox {
                            Txt("Before you play", .title)
                            Txt("Never act as, imitate or draw a prophet or a Companion. When their names come up, stick to true facts and speak with respect.", .body)
                            AppButton("Got it") {
                                if !store.data.rulesSeen.contains(game.id) { store.data.rulesSeen.append(game.id) }
                                withAnimation(.easeOut(duration: 0.2)) { showing = false }
                            }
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
                .stroke(left <= 5 ? Palette.wrong : Palette.gold, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(.linear(duration: 1), value: left)
            Text(verbatim: "\(left)")
                .font(.system(size: 24, weight: .bold, design: .rounded))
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
