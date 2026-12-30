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

    private var menu: some View {
        Page(title: "Heads Up", camp: true) {
            if stage == .setup { setup } else { results }
        } footer: {
            AppButton(stage == .setup ? "Start" : "Play again", icon: "play.fill", action: begin)
            if stage == .result { AppButton("Change deck", tone: .light) { stage = .setup } }
        }
    }

    @ViewBuilder private var setup: some View {
        Txt("Deck", .heading)
        Flow {
            Chip(label: "Categories", selected: !myStories) { myStories = false }
            Chip(label: "My stories (\(ownDeck.count))", selected: myStories) { if ownDeck.count >= 3 { myStories = true } }
        }
        if ownDeck.count < 3 {
            Txt("Finish 3 stories to play with your own deck.", .small, color: Palette.muted)
        }
        if !myStories { CategoryPicker(picked: $picked) }
        Txt("Round length", .heading)
        Flow {
            ForEach([30, 60, 90], id: \.self) { value in
                Chip(label: "\(value) seconds", selected: seconds == value) { seconds = value }
            }
        }
    }

    @ViewBuilder private var results: some View {
        VStack(spacing: Space.xs) {
            LampWindow()
            Txt("\(score) correct", .hero, align: .center)
        }
        .frame(maxWidth: .infinity)
        ForEach(guesses) { guess in
            HStack(spacing: Space.sm) {
                Image(systemName: guess.correct ? "checkmark.circle.fill" : "arrow.uturn.right.circle.fill")
                    .font(.system(size: 22))
                    .foregroundStyle(guess.correct ? Palette.right : Palette.muted)
                Txt(guess.word, .bodyStrong, color: guess.correct ? Palette.ink : Palette.muted)
                Spacer()
                Txt(guess.correct ? "Correct" : "Passed", .small, color: Palette.muted)
            }
        }
    }

    // MARK: The sideways screen

    private var sideways: some View {
        GeometryReader { geo in
            Group {
                if stage == .ready { getReady } else { board }
            }
            .frame(width: geo.size.height, height: geo.size.width)
            .rotationEffect(.degrees(90))
            .position(x: geo.size.width / 2, y: geo.size.height / 2)
        }
        .background(boardColor.ignoresSafeArea())
        .overlay(alignment: .topTrailing) {
            Button {
                tilt.stop()
                stage = .setup
            } label: {
                Image(systemName: "xmark").font(.system(size: 19, weight: .semibold)).foregroundStyle(Palette.white).frame(width: 52, height: 52).contentShape(Rectangle())
            }
            .accessibilityLabel("Stop this round")
            .padding(.trailing, 8)
        }
        .animation(.easeOut(duration: 0.15), value: flash)
        .statusBarHidden()
        .keepsAwake()
    }

    private var boardColor: Color {
        guard let flash else { return Palette.green }
        return flash ? Palette.right : Palette.wrong
    }

    private var getReady: some View {
        VStack(spacing: Space.md) {
            Txt("Phone on your forehead", .hero, color: Palette.cream, align: .center)
            Txt("Tap when you're ready", .heading, color: Palette.gold, align: .center)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .contentShape(Rectangle())
        .onTapGesture(perform: play)
        .accessibilityAddTraits(.isButton)
    }

    private var board: some View {
        HStack(spacing: Space.md) {
            sideButton("Pass", icon: "arrow.uturn.right", tint: Palette.goldSoft) { answer(false) }
            VStack(spacing: Space.md) {
                CountdownRing(seconds: seconds, onEnd: end)
                    .padding(6)
                    .background(Palette.cream, in: Circle())
                Text(verbatim: flash == nil ? word : (flash == true ? "Correct!" : "Pass"))
                    .font(.custom(FontName.display, size: 64, relativeTo: .largeTitle))
                    .minimumScaleFactor(0.4)
                    .lineLimit(2)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(Palette.white)
            }
            .frame(maxWidth: .infinity)
            sideButton("Correct", icon: "checkmark", tint: Palette.gold) { answer(true) }
        }
        .padding(.horizontal, Space.xxl)
    }

    private func sideButton(_ title: String, icon: String, tint: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 6) {
                Image(systemName: icon).font(.system(size: 26, weight: .bold))
                Text(verbatim: title).font(TextStyle.small.font)
            }
            .foregroundStyle(Palette.night)
            .frame(width: 92, height: 92)
            .background(tint, in: Circle())
        }
        .buttonStyle(PressStyle())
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
