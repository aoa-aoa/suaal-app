import SwiftUI

// The films that show how each game is played. They're drawn from the same
// flat pieces as the games, so what you learn from looks like what you play.

/// Every scene uses the same 340 × 290 stage, which scales as one. A phase of
/// 0.82 is the Reduce Motion still.
struct TutorialArt: View {
    let game: Game
    let step: Int
    let phase: Double

    var body: some View {
        GeometryReader { proxy in
            ZStack {
                switch game {
                case .imposter: FilmImposter(step: step, phase: phase)
                case .headsUp: FilmHeadsUp(step: step, phase: phase)
                case .charades: FilmCharades(step: step, phase: phase)
                case .guessWho: FilmGuessWho(step: step, phase: phase)
                case .battle: FilmBattle(step: step, phase: phase)
                }
            }
            .frame(width: 340, height: 290)
            .scaleEffect(proxy.size.width / 340)
            .position(x: proxy.size.width / 2, y: proxy.size.height / 2)
        }
    }
}

func ease(_ time: Double, _ start: Double, _ end: Double) -> Double {
    let x = min(1, max(0, (time - start) / (end - start)))
    return x * x * (3 - 2 * x)
}

private let brown = Color(hex: 0x4A1A12)
private let filmPaper = Color(hex: 0xFFF6E0)

/// A name on a flat tile.
private struct FilmTile: View {
    let name: String
    var fill = Lamp.cream
    var ink = Lamp.ink
    var size: CGFloat = 18

    var body: some View {
        Text(verbatim: name)
            .font(.system(size: size, weight: .semibold))
            .foregroundStyle(ink)
            .fixedSize()
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(fill, in: RoundedRectangle(cornerRadius: 13, style: .continuous))
    }
}

/// Something said out loud.
private struct FilmBubble: View {
    let text: String
    var fill = Lamp.glow
    var ink = Lamp.ink
    var size: CGFloat = 18

    var body: some View {
        Text(verbatim: text)
            .font(.system(size: size, weight: .bold))
            .fixedSize()
            .foregroundStyle(ink)
            .padding(.horizontal, 15)
            .padding(.vertical, 9)
            .background(fill, in: Capsule())
    }
}

// MARK: - Imposter

private struct FilmImposter: View {
    let step: Int
    let phase: Double

    var body: some View {
        ZStack {
            ForEach(0..<4) { tile($0) }
            if step == 2 {
                bubble("The cave", 0.05, 84, 30)
                bubble("A caliph", 0.25, 256, 30)
                bubble("Strong?", 0.45, 256, 262)
            }
        }
    }

    private func tile(_ index: Int) -> some View {
        let odd = index == 3
        let start = odd ? 0.15 : 0.05 + Double(index) * 0.16
        let reset = step == 3 ? ease(phase, 0.88, 1) : 0
        let turn = step == (odd ? 1 : 0) ? ease(phase, start, start + 0.26) : (odd && step == 0 ? 0 : 1 - reset)
        let up = turn >= 0.5
        let picked = odd && step == 3 ? ease(phase, 0.55, 0.7) * (1 - reset) : 0
        let votes = odd && step == 3 ? Int(ease(phase, 0.05, 0.5) * 3.01) : 0
        return FilmTile(
            name: up ? (odd ? "’Umar" : "Abu Bakr") : "",
            fill: up ? (odd && (step == 1 || picked > 0.5) ? Lamp.glow : Lamp.cream) : Game.imposter.world.frame,
            size: 22
        )
        .overlay(alignment: .top) {
            HStack(spacing: 5) {
                ForEach(0..<votes, id: \.self) { _ in
                    Circle().fill(Lamp.glow).frame(width: 20, height: 20)
                        .overlay { Image(systemName: "checkmark").font(.system(size: 10, weight: .black)).foregroundStyle(Lamp.ink) }
                }
            }
            .offset(y: -28)
            .opacity(1 - reset)
        }
        .frame(width: 150, height: 78)
        .rotation3DEffect(.degrees(180 * (up ? turn - 1 : turn)), axis: (0, 1, 0), perspective: 0.4)
        .scaleEffect(1 + 0.08 * picked)
        .position(x: index.isMultiple(of: 2) ? 88 : 252, y: index < 2 ? 98 : 196)
    }

    private func bubble(_ text: String, _ delay: Double, _ x: Double, _ y: Double) -> some View {
        let show = ease(phase, delay, delay + 0.18) * (1 - ease(phase, 0.9, 1))
        return FilmBubble(text: text).opacity(show).position(x: x, y: y + (y > 145 ? 10 : -10) * (1 - show))
    }
}

// MARK: - Heads Up

private struct FilmHeadsUp: View {
    let step: Int
    let phase: Double

    var body: some View {
        let raise = step == 0 ? ease(phase, 0.04, 0.55) : 1 - (step == 3 ? ease(phase, 0.9, 1) : 0)
        let direction = step == 2 ? 1.0 : -1.0
        let tilt = step < 2 ? 0 : ease(phase, 0.12, 0.45) - ease(phase, 0.55, 0.75)
        let flash = step < 2 ? 0 : ease(phase, 0.36, 0.46) * (1 - ease(phase, 0.88, 0.96))
        ZStack {
            RoundedRectangle(cornerRadius: 30, style: .continuous)
                .fill(flash > 0.5 ? (step == 2 ? Palette.right : World.dusk.wall) : World.house.frame)
                .overlay { RoundedRectangle(cornerRadius: 30, style: .continuous).strokeBorder(Lamp.cream, lineWidth: 5) }
                .overlay {
                    Text(verbatim: flash < 0.5 ? "Zamzam" : (step == 2 ? "Correct!" : "Pass"))
                        .font(.custom(FontName.display, fixedSize: 58))
                        .foregroundStyle(Lamp.cream)
                }
                .frame(width: 292, height: 144)
                .rotation3DEffect(.degrees(-direction * 58 * tilt), axis: (1, 0, 0), perspective: 0.7)
                .rotationEffect(.degrees(-14 * (1 - raise)))
                .position(x: 170, y: 176 - raise * 66 + direction * 24 * tilt)
                .opacity(ease(raise, 0, 0.15))
            if step == 1 {
                clue("It’s water", 88, 0.05)
                clue("In Makkah", 246, 0.32)
            } else if step > 1 {
                Image(systemName: step == 2 ? "arrow.down" : "arrow.up")
                    .font(.system(size: 32, weight: .black))
                    .foregroundStyle(Lamp.ink)
                    .frame(width: 56, height: 56)
                    .background(Lamp.glow, in: Circle())
                    .opacity(ease(phase, 0, 0.15) * (1 - ease(phase, 0.88, 0.96)))
                    .position(x: 170, y: 244 + direction * tilt * 14)
            }
        }
    }

    private func clue(_ text: String, _ x: Double, _ delay: Double) -> some View {
        let show = ease(phase, delay, delay + 0.2) * (1 - ease(phase, 0.9, 1))
        return FilmBubble(text: text, size: 20).opacity(show).position(x: x, y: 250 - 14 * show)
    }
}

// MARK: - Charades

private struct FilmCharades: View {
    let step: Int
    let phase: Double

    var body: some View {
        switch step {
        case 0:
            let show = ease(phase, 0, 0.12) * (1 - ease(phase, 0.92, 1))
            VStack(spacing: 0) {
                VStack(spacing: 8) {
                    Text(verbatim: "Only you look").font(.system(size: 16, weight: .semibold))
                    Text(verbatim: "Suhoor").font(.custom(FontName.display, fixedSize: 48))
                }
                .foregroundStyle(brown)
                .padding(.top, 50)
                .frame(width: 214, height: 250)
                .background(filmPaper, in: WindowShape())
                RoundedRectangle(cornerRadius: 3).fill(Lamp.glow).frame(width: 236, height: 11)
            }
            .offset(y: 14 * (1 - show))
            .opacity(show)
        case 1:
            clockFace(from: 60, rule: "Act. No talking.", guess: "Eating?")
        default:
            sketch
        }
    }

    private func clockFace(from: Int, rule: String, guess: String) -> some View {
        let show = ease(phase, 0, 0.12) * (1 - ease(phase, 0.92, 1))
        let said = ease(phase, 0.45, 0.62)
        return ZStack {
            VStack(spacing: -6) {
                Text(verbatim: "\(from - Int(phase * 5))").font(.custom(FontName.display, fixedSize: 130)).monospacedDigit()
                Text(verbatim: rule).font(.system(size: 19, weight: .semibold))
            }
            .foregroundStyle(brown)
            .frame(width: 290, height: 230)
            .background(Lamp.glow, in: RoundedRectangle(cornerRadius: 28, style: .continuous))
            FilmBubble(text: guess, fill: Lamp.cream, size: 22).opacity(said).offset(x: 84, y: -112 + 8 * (1 - said))
        }
        .opacity(show)
    }

    private var sketch: some View {
        let said = step == 3 ? ease(phase, 0.3, 0.5) : 0
        let show = step == 2 ? ease(phase, 0, 0.1) : 1 - ease(phase, 0.9, 1)
        return ZStack {
            RoundedRectangle(cornerRadius: 24, style: .continuous).fill(filmPaper).frame(width: 220, height: 240)
            LanternSketch(progress: step == 2 ? ease(phase, 0.08, 0.8) : 1).scaleEffect(1.22)
            if step == 3 {
                FilmBubble(text: "Lantern!", size: 24).scaleEffect(0.9 + 0.1 * said).opacity(said).offset(x: 74, y: -108)
            }
        }
        .opacity(show)
    }
}

private struct LanternSketch: View {
    let progress: Double

    var body: some View {
        let line = Path { path in
            path.move(to: CGPoint(x: 74, y: 36))
            path.addArc(center: CGPoint(x: 74, y: 23), radius: 13, startAngle: .degrees(90), endAngle: .degrees(450), clockwise: false)
            path.addLine(to: CGPoint(x: 23, y: 68))
            path.addLine(to: CGPoint(x: 125, y: 68))
            path.addLine(to: CGPoint(x: 74, y: 36))
            path.move(to: CGPoint(x: 30, y: 69))
            path.addLine(to: CGPoint(x: 41, y: 141))
            path.addLine(to: CGPoint(x: 107, y: 141))
            path.addLine(to: CGPoint(x: 118, y: 69))
            path.move(to: CGPoint(x: 55, y: 69))
            path.addLine(to: CGPoint(x: 61, y: 141))
            path.move(to: CGPoint(x: 92, y: 69))
            path.addLine(to: CGPoint(x: 87, y: 141))
            path.move(to: CGPoint(x: 41, y: 141))
            path.addLine(to: CGPoint(x: 29, y: 156))
            path.addLine(to: CGPoint(x: 119, y: 156))
            path.addLine(to: CGPoint(x: 107, y: 141))
        }
        let stroke = line.trimmedPath(from: 0, to: progress)
        ZStack {
            Image(systemName: "flame.fill")
                .font(.system(size: 30))
                .foregroundStyle(Color(hex: 0xDD7622))
                .position(x: 74, y: 114)
                .opacity(ease(progress, 0.91, 1))
            stroke.stroke(brown, style: StrokeStyle(lineWidth: 5, lineCap: .round, lineJoin: .round))
            if let tip = stroke.currentPoint {
                Image(systemName: "pencil")
                    .font(.system(size: 46, weight: .bold))
                    .foregroundStyle(Lamp.amber)
                    .position(x: tip.x + 18, y: tip.y - 18)
                    .opacity(1 - ease(progress, 0.94, 1))
            }
        }
        .frame(width: 148, height: 165)
    }
}

// MARK: - Guess Who

private struct FilmGuessWho: View {
    let step: Int
    let phase: Double
    private let names = ["’Umar", "Bilal", "Khadijah", "’Ali", "Talhah", "Fatimah"]

    var body: some View {
        ZStack {
            ForEach(names.indices, id: \.self) { tile($0) }
            switch step {
            case 0:
                let show = ease(phase, 0.3, 0.5) * (1 - ease(phase, 0.92, 1))
                Text(verbatim: "Who is it?").font(.custom(FontName.display, fixedSize: 38)).foregroundStyle(Lamp.cream).opacity(show).position(x: 170, y: 48)
            case 1, 2:
                let ask = step == 1 ? ease(phase, 0, 0.18) : 1 - ease(phase, 0.85, 1)
                let yes = step == 1 ? ease(phase, 0.4, 0.58) : ask
                FilmBubble(text: "Did they call the adhan?", fill: Lamp.cream, size: 17).opacity(ask).position(x: 126, y: 46)
                FilmBubble(text: "Yes", size: 20).scaleEffect(0.8 + 0.2 * yes).opacity(yes).position(x: 294, y: 46)
            default:
                let show = ease(phase, 0.35, 0.55) * (1 - ease(phase, 0.9, 1))
                Text(verbatim: "It’s Bilal!").font(.custom(FontName.display, fixedSize: 42)).foregroundStyle(Lamp.glow).opacity(show).position(x: 170, y: 48)
            }
        }
    }

    private func tile(_ index: Int) -> some View {
        let bilal = index == 1
        let opening = 0.02 + Double(index) * 0.06
        let shown = step == 0 ? ease(phase, opening, opening + 0.18) : 1
        let fading = [0.10, 0, 0.22, 0.34, 0.46, 0.58][index]
        let back = step == 3 ? ease(phase, 0.9, 1) : 0
        let out = bilal || step < 2 ? 0 : (step == 2 ? ease(phase, fading, fading + 0.14) : 1 - back)
        let chosen = bilal && step == 3 ? ease(phase, 0.1, 0.35) * (1 - back) : 0
        return FilmTile(
            name: names[index],
            fill: chosen > 0.5 ? Lamp.glow : (out > 0.5 ? Game.guessWho.world.frame : Lamp.cream),
            ink: out > 0.5 ? Color(hex: 0xD5D8BE) : Lamp.ink
        )
        .frame(width: 104, height: 74)
        .scaleEffect((0.9 + 0.1 * shown) * (1 + 0.1 * chosen))
        .opacity(shown)
        .position(x: 58.0 + 112 * Double(index % 3), y: index < 3 ? 136 : 220)
        .zIndex(chosen)
    }
}

// MARK: - Battle

private struct FilmBattle: View {
    let step: Int
    let phase: Double

    var body: some View {
        let show = step == 0 ? ease(phase, 0, 0.2) : (step == 2 ? 1 - ease(phase, 0.92, 1) : 1)
        let end = step == 2 ? ease(phase, 0, 0.2) : 0
        let picked = step == 0 ? 0 : ease(phase, 0.12, 0.26)
        ZStack {
            VStack(spacing: 12) {
                Text(verbatim: "How long did Nuh stay\namong his people?")
                    .font(.system(size: 22, weight: .semibold, design: .serif))
                    .multilineTextAlignment(.center)
                    .foregroundStyle(Lamp.cream)
                option("500 years", 0)
                option("950 years", picked)
            }
            .opacity(1 - end)
            .position(x: 170, y: 92)
            Text(verbatim: "You win!")
                .font(.custom(FontName.display, fixedSize: 62))
                .foregroundStyle(Lamp.glow)
                .opacity(ease(phase, 0.35, 0.55) * end)
                .position(x: 170, y: 84)
            side("You", step == 0 ? 0 : (step == 1 ? (phase > 0.4 ? 1 : 0) : 1 + Int(ease(phase, 0.08, 0.4) * 3.01)), Lamp.glow).position(x: 82, y: 238 - 24 * end)
            side("Rival", step == 2 ? Int(ease(phase, 0.08, 0.4) * 3.01) : 0, Lamp.cream).position(x: 258, y: 238 - 24 * end)
        }
        .opacity(show)
    }

    private func option(_ text: String, _ on: Double) -> some View {
        Text(verbatim: text)
            .font(.system(size: 18, weight: .semibold))
            .foregroundStyle(Lamp.ink)
            .frame(width: 250, height: 44)
            .background(on > 0.5 ? Lamp.glow : Lamp.cream, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private func side(_ name: String, _ lit: Int, _ color: Color) -> some View {
        VStack(spacing: 8) {
            Text(verbatim: name).font(.system(size: 17, weight: .semibold)).foregroundStyle(Lamp.cream)
            HStack(spacing: 6) {
                ForEach(0..<5, id: \.self) { window in
                    MiniWindow().fill(window < lit ? color : Color.white.opacity(0.2)).frame(width: 23, height: 29)
                }
            }
        }
    }
}
