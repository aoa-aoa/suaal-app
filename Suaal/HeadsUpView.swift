import CoreMotion
import SwiftUI

/// Phone sideways on your forehead. Tilt down for correct, up to pass. The
/// buttons do the same job, so it also works in the simulator.
struct HeadsUpView: View {
    @Environment(Store.self) private var store

    private enum Stage { case setup, ready, playing, result }

    private struct Guess: Identifiable {
        let id = UUID()
        let word: String
        let correct: Bool
    }

    @State private var stage: Stage = .setup
    @State private var picked: Set<GameCategory> = [.prophets, .places]
    @State private var myStories = false
    @State private var seconds = 60
    @State private var deck: [String] = []
    @State private var index = 0
    @State private var guesses: [Guess] = []
    @State private var flash: Bool?
    @State private var tilt = TiltReader()

    private let world = Game.headsUp.world
    private var ownDeck: [String] { Library.chapters.filter { store.isDone($0) }.map(\.title) }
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
                GameChip(label: "Word packs", on: !myStories, world: world) { myStories = false }
                GameChip(label: "My stories (\(ownDeck.count))", on: myStories, world: world) { if ownDeck.count >= 3 { myStories = true } }
            }
            if ownDeck.count < 3 {
                Text(verbatim: "Finish 3 stories to play with your own.").font(.system(.body)).fixedSize(horizontal: false, vertical: true)
            }
            if !myStories {
                gameHeading("Pick your packs")
                CategoryPicker(picked: $picked, world: world)
            }
            gameHeading("How long?")
            Flow {
                ForEach([30, 60, 90], id: \.self) { value in
                    GameChip(label: "\(value) seconds", on: seconds == value, world: world) { seconds = value }
                }
            }
        } buttons: {
            WallButton("Start", main: true, action: begin)
        }
    }

    private var results: some View {
        GameScreen(title: "Heads Up", world: world) {
            VStack(alignment: .leading, spacing: 0) {
                Text(verbatim: "\(score)").font(.custom(FontName.display, fixedSize: 120)).foregroundStyle(Lamp.glow)
                Text(verbatim: "correct in \(seconds) seconds").font(.system(.title3, weight: .semibold))
            }
            .accessibilityElement(children: .combine)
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
            WallButton("Next player", main: true, action: begin)
            WallButton("Change words") { stage = .setup }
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
            Text(verbatim: "Phone on your forehead").font(.custom(FontName.display, fixedSize: 56))
            Text(verbatim: "Screen facing your friends. Tap anywhere to start.").font(.system(size: 22, weight: .medium))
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
        var words = ownDeck
        if !myStories || words.count < 3 {
            words = picked.flatMap { GameContent.headsUp[$0] ?? [] }
        }
        deck = words.shuffled()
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
