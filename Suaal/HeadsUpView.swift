import CoreMotion
import SwiftUI

/// Phone sideways on your forehead. Tilt down for correct, up to pass. The
/// buttons do the same job, so it also works in the simulator.
struct HeadsUpView: View {
    @Environment(Store.self) private var store

    private enum Stage { case setup, ready, playing, result }

    private enum Source { case packs, stories, mine }

    private struct Guess: Identifiable {
        let id = UUID()
        let word: String
        let correct: Bool
    }

    @State private var stage: Stage = .setup
    @State private var picked: Set<GameCategory> = [.prophets, .places]
    @State private var source: Source = .packs
    @State private var newWord = ""
    @State private var teams = false
    @State private var scores = [0, 0]
    @State private var team = 0
    @FocusState private var typing: Bool
    @State private var seconds = 60
    @State private var deck: [String] = []
    @State private var index = 0
    @State private var guesses: [Guess] = []
    @State private var flash: Bool?
    @State private var tilt = TiltReader()

    private let world = Game.headsUp.world
    private var ownDeck: [String] { Library.chapters.filter { store.isDone($0) }.map(\.title) }
    private var myWords: [String] { store.data.myWords ?? [] }

    /// Every word they could get with what's picked.
    private var pool: [String] {
        switch source {
        case .packs: return GameCategory.allCases.filter(picked.contains).flatMap { GameContent.headsUp[$0] ?? [] }
        case .stories: return ownDeck
        case .mine: return myWords
        }
    }

    private var score: Int { guesses.filter(\.correct).count }

    var body: some View {
        ZStack {
            switch stage {
            case .setup, .result: menu
            case .ready, .playing: sideways
            }
        }
        .onDisappear { tilt.stop() }
    }

    @ViewBuilder private var menu: some View {
        if stage == .setup { setup } else { results }
    }

    private var setup: some View {
        GameScreen(title: "Heads Up", world: world) {
            displayText("What are you guessing?", size: 36).fixedSize(horizontal: false, vertical: true).accessibilityAddTraits(.isHeader)
            Flow {
                GameChip(label: "Word packs", on: source == .packs, world: world) { source = .packs }
                GameChip(label: "Stories you’ve finished", on: source == .stories, world: world) { source = .stories }
                GameChip(label: "Your own words", on: source == .mine, world: world) { source = .mine }
            }
            switch source {
            case .packs:
                gameHeading("Pick your packs")
                CategoryPicker(picked: $picked, world: world)
            case .stories:
                Text(verbatim: ownDeck.count < 3 ? "Finish 3 stories to play with them. You’ve finished \(ownDeck.count)." : "\(ownDeck.count) stories to guess.")
                    .font(.system(.body))
                    .fixedSize(horizontal: false, vertical: true)
            case .mine:
                ownWords
            }
            gameHeading("Keep score?")
            Flow {
                GameChip(label: "Just for fun", on: !teams, world: world) { teams = false }
                GameChip(label: "Two teams", on: teams, world: world) { teams = true }
            }
            gameHeading("How long?")
            Flow {
                ForEach([30, 60, 90], id: \.self) { value in
                    GameChip(label: "\(value) seconds", on: seconds == value, world: world) { seconds = value }
                }
            }
        } buttons: {
            WallButton(pool.count < 3 ? "You need at least 3 words" : "Start", main: pool.count >= 3) {
                scores = [0, 0]
                team = 0
                begin()
            }
            .disabled(pool.count < 3)
        }
    }

    @ViewBuilder private var ownWords: some View {
        gameHeading("Your words")
        HStack(spacing: Space.xs) {
            TextField("Add a word", text: $newWord, prompt: Text(verbatim: "Add a word").foregroundStyle(Lamp.cream.opacity(0.8)))
                .font(.system(.body, weight: .semibold))
                .textInputAutocapitalization(.sentences)
                .submitLabel(.done)
                .focused($typing)
                .onSubmit(addWord)
                .padding(.horizontal, Space.md)
                .frame(minHeight: 50)
                .background(world.frame, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            Button(action: addWord) {
                Image(systemName: "plus").iconSize(.title3).frame(minWidth: 48, minHeight: 48).contentShape(Rectangle())
            }
            .accessibilityLabel("Add this word")
        }
        if myWords.isEmpty {
            Text(verbatim: "Family jokes, places you’ve been, favourite foods. They stay on this phone.").font(.system(.body)).fixedSize(horizontal: false, vertical: true)
        } else {
            Flow {
                ForEach(myWords, id: \.self) { word in
                    Button { store.data.myWords = myWords.filter { $0 != word } } label: {
                        HStack(spacing: 8) {
                            Text(verbatim: word)
                            Image(systemName: "xmark").iconSize(.footnote, .bold)
                        }
                        .font(.system(.callout, weight: .semibold))
                        .multilineTextAlignment(.leading)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .frame(minHeight: 46)
                        .background(world.frame, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                    }
                    .buttonStyle(PressStyle())
                    .accessibilityLabel("Remove \(word)")
                }
            }
        }
    }

    /// Keeps the keyboard up, so several can be added in a row.
    private func addWord() {
        let word = String(newWord.trimmingCharacters(in: .whitespacesAndNewlines).prefix(40))
        newWord = ""
        guard !word.isEmpty else { return typing = false }
        typing = true
        if !myWords.contains(where: { $0.caseInsensitiveCompare(word) == .orderedSame }) { store.data.myWords = [word] + myWords }
    }

    private var results: some View {
        GameScreen(title: teams ? "Team \(team + 1)" : "Heads Up", world: world) {
            VStack(alignment: .leading, spacing: 0) {
                Text(verbatim: "\(score)").font(.custom(FontName.display, fixedSize: 120)).foregroundStyle(Lamp.glow)
                Text(verbatim: guesses.count >= deck.count ? "correct, and that’s every word" : "correct in \(seconds) seconds").font(.system(.title3, weight: .semibold))
            }
            .accessibilityElement(children: .combine)
            if teams { scoreboard }
            VStack(spacing: 0) {
                ForEach(guesses) { guess in
                    HStack(spacing: 12) {
                        Text(verbatim: guess.word).font(.system(.title3, weight: .semibold))
                        Spacer(minLength: 0)
                        if guess.correct {
                            Image(systemName: "checkmark").iconSize(.title3, .bold).foregroundStyle(Lamp.glow).accessibilityLabel("Correct")
                        } else {
                            Text(verbatim: "Passed").font(.system(.body))
                        }
                    }
                    .multilineTextAlignment(.leading)
                    .padding(.vertical, 8)
                    .frame(minHeight: 52)
                    .overlay(alignment: .top) { Rectangle().fill(Color.white.opacity(0.18)).frame(height: 1) }
                    .accessibilityElement(children: .combine)
                }
            }
        } buttons: {
            WallButton(teams ? "Pass to Team \(2 - team)" : "Next player", main: true) {
                if teams { team = 1 - team }
                begin()
            }
            WallButton("Change words") { stage = .setup }
        }
    }

    private var scoreboard: some View {
        HStack(spacing: 12) {
            ForEach(0..<2, id: \.self) { index in
                VStack(spacing: 0) {
                    Text(verbatim: "Team \(index + 1)").font(.system(.subheadline, weight: .semibold))
                    displayText("\(scores[index])", size: 40)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background(world.frame, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                .accessibilityElement(children: .combine)
            }
        }
    }

    // MARK: The sideways screen

    /// Drawn sideways, so it works even when the phone's rotation is locked.
    private var sideways: some View {
        GeometryReader { geo in
            let full = CGSize(width: geo.size.width, height: geo.size.height + geo.safeAreaInsets.top + geo.safeAreaInsets.bottom)
            Group {
                if stage == .ready { getReady } else { board(geo.safeAreaInsets) }
            }
            .frame(width: full.height, height: full.width)
            .rotationEffect(.degrees(90))
            .position(x: full.width / 2, y: full.height / 2)
            .ignoresSafeArea()
        }
        .foregroundStyle(Lamp.cream)
        .background(boardColor.ignoresSafeArea())
        .overlay(alignment: .topTrailing) {
            Button {
                tilt.stop()
                stage = .setup
            } label: {
                Image(systemName: "xmark").font(.system(size: 19, weight: .semibold)).foregroundStyle(Lamp.cream).frame(width: 52, height: 52).contentShape(Rectangle())
            }
            .accessibilityLabel("Stop this round")
            .padding(.trailing, 6)
        }
        .animation(.easeOut(duration: 0.15), value: flash)
        .statusBarHidden()
        .keepsAwake()
    }

    /// The whole screen changes, so the room can see it without reading.
    private var boardColor: Color {
        guard let flash else { return world.wall }
        return flash ? Palette.right : World.dusk.wall
    }

    private var getReady: some View {
        VStack(spacing: Space.sm) {
            Text(verbatim: teams ? "Team \(team + 1)" : "Phone on your forehead").font(.custom(FontName.display, fixedSize: teams ? 96 : 56))
            Text(verbatim: (teams ? "Phone on your forehead, screen" : "Screen") + " facing your friends. Tap anywhere to start.").font(.system(size: 22, weight: .medium))
        }
        .multilineTextAlignment(.center)
        .minimumScaleFactor(0.6)
        .padding(.horizontal, 70)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .contentShape(Rectangle())
        .onTapGesture(perform: play)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
    }

    private func board(_ safe: EdgeInsets) -> some View {
        HStack(spacing: 0) {
            sideButton("Pass", inset: safe.top, leading: true) { answer(false) }
            VStack(spacing: 0) {
                GameClock(seconds: seconds, onEnd: end) { left in
                    Text(verbatim: "\(left)").font(.custom(FontName.display, fixedSize: 44)).foregroundStyle(Lamp.glow)
                }
                .padding(.top, 14)
                BigWord(word: flash == nil ? word : (flash == true ? "Correct!" : "Pass"))
                    .padding(.horizontal, 14)
                    .padding(.bottom, 24)
            }
            sideButton("Correct", inset: safe.bottom, leading: false) { answer(true) }
        }
    }

    /// The whole end of the screen, so it can be hit without looking.
    private func sideButton(_ title: String, inset: CGFloat, leading: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(verbatim: title)
                .font(.system(size: 21, weight: .semibold))
                .frame(width: 96)
                .frame(maxHeight: .infinity)
                .padding(leading ? .leading : .trailing, max(inset, 10))
                .background(Color.black.opacity(0.24))
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private var word: String { deck.isEmpty ? "" : deck[index % deck.count] }

    // MARK: Playing

    private func begin() {
        typing = false
        deck = store.wordDeck(pool)
        index = 0
        guesses = []
        flash = nil
        stage = .ready
    }

    private func play() {
        stage = .playing
        tilt.start { correct in answer(correct) }
    }

    private func answer(_ correct: Bool) {
        guard stage == .playing, flash == nil else { return }
        guesses.append(Guess(word: word, correct: correct))
        store.played(word, from: pool)
        if correct { Haptic.good() } else { Haptic.tap() }
        flash = correct
        Task {
            try? await Task.sleep(for: .milliseconds(650))
            flash = nil
            if guesses.count >= deck.count { end() } else { index += 1 }
        }
    }

    private func end() {
        guard stage == .playing else { return }
        tilt.stop()
        store.earn(5 + score)
        if teams { scores[team] += score }
        stage = .result
    }
}

/// Watches for the phone tipping forward or back. It has to come upright again
/// before the next tilt counts.
final class TiltReader {
    private let manager = CMMotionManager()
    private var armed = false

    func start(_ onTilt: @escaping (Bool) -> Void) {
        guard manager.isDeviceMotionAvailable else { return }
        armed = false
        manager.deviceMotionUpdateInterval = 0.05
        manager.startDeviceMotionUpdates(to: .main) { [weak self] motion, _ in
            guard let self, let z = motion?.gravity.z else { return }
            if abs(z) < 0.35 {
                self.armed = true
            } else if self.armed && z > 0.72 {
                self.armed = false      // screen facing the floor
                onTilt(true)
            } else if self.armed && z < -0.72 {
                self.armed = false      // screen facing the ceiling
                onTilt(false)
            }
        }
    }

    func stop() { manager.stopDeviceMotionUpdates() }
}
