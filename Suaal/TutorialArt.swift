import SwiftUI

/// Each composition uses the same 340 × 290 stage. The artwork, live type
/// and pivots all scale together. A phase of 0.82 is the Reduce Motion still.
struct TutorialArt: View {
    let game: Game
    let step: Int
    let phase: Double

    var body: some View {
        GeometryReader { proxy in
            ZStack {
                switch game {
                case .imposter: FilmTable(step: step, phase: phase)
                case .headsUp: FilmTilt(step: step, phase: phase)
                case .charades: FilmCharades(step: step, phase: phase)
                case .guessWho: FilmBoard(step: step, phase: phase)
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

struct FilmCard: View {
    let name: String
    var size: CGFloat = 17
    var ink = Palette.green
    var faceUp = true

    var body: some View {
        Image(decorative: faceUp ? "film-card" : "film-back")
            .resizable()
            .shadow(color: .black.opacity(0.44), radius: 2, y: 3)
            .overlay {
                if faceUp {
                    Text(verbatim: name)
                        .font(.system(size: size, weight: .bold, design: .serif))
                        .foregroundStyle(ink)
                        .fixedSize()
                }
            }
    }
}

struct FilmClue: View {
    let text: String
    var up = false
    var tint = Lamp.cream        // the answers are coloured, with pale words
    var size: CGFloat = 19

    var body: some View {
        Text(verbatim: text)
            .font(.system(size: size, weight: .bold, design: .rounded))
            .fixedSize()
            .foregroundStyle(tint == Lamp.cream ? Lamp.ink : Palette.white)
            .padding(.horizontal, 15)
            .padding(.vertical, 9)
            .background(tint, in: RoundedRectangle(cornerRadius: 14))
            .background(alignment: up ? .top : .bottom) {
                Rectangle().fill(tint).frame(width: 15, height: 15)
                    .rotationEffect(.degrees(45))
                    .offset(y: up ? -3 : 3)
            }
            .compositingGroup()
            .shadow(color: .black.opacity(0.35), radius: 3, y: 3)
    }
}

private struct FilmTable: View {
    let step: Int
    let phase: Double

    var body: some View {
        ZStack {
            Image(decorative: "film-table").resizable()
            ForEach(0..<4) { index in
                card(index)
            }
            if step == 2 {
                clue("The cave", 0, 98, 31)
                clue("A caliph", 0.23, 238, 31)
                clue("Strong?", 0.45, 233, 258)
            }
            if step == 3 {
                ForEach(0..<3) { index in
                    vote(index)
                }
            }
        }
    }

    private func card(_ index: Int) -> some View {
        let odd = index == 3
        let start = odd ? 0.12 : 0.05 + Double(index) * 0.16
        let reset = step == 3 ? ease(phase, 0.86, 1) : 0
        let turn = step == (odd ? 1 : 0) ? ease(phase, start, start + 0.29) : (odd && step == 0 ? 0 : 1 - reset)
        let peak = sin(turn * .pi)
        let lift = odd && step == 1 ? ease(phase, 0.26, 0.52) * (1 - ease(phase, 0.86, 1)) : 0
        let voted = odd && step == 3 ? ease(phase, 0.58, 0.75) * (1 - reset) : 0
        let x = index.isMultiple(of: 2) ? 111.0 : 224.0
        let y = index < 2 ? 94.0 : 193.0
        let angle = [-6.0, 5, 4, -5][index]
        return FilmCard(name: odd ? "'Umar" : "Abu Bakr", ink: odd ? Palette.wrong : Palette.green, faceUp: turn >= 0.5)
            .frame(width: 103, height: 58)
            .rotation3DEffect(.degrees(180 * (turn < 0.5 ? turn : turn - 1)), axis: (0, 1, 0), perspective: 0.45)
            .rotationEffect(.degrees(angle * (1 - lift - voted)))
            .scaleEffect(1 + 0.09 * peak + 0.21 * lift + 0.13 * voted)
            .shadow(color: .yellow.opacity(lift + voted), radius: 12)
            .position(x: x + 5 * (lift + voted), y: y - 8 * peak - 4 * lift + 4 * voted)
    }

    private func clue(_ text: String, _ delay: Double, _ x: Double, _ y: Double) -> some View {
        let appear = ease(phase, delay, delay + 0.18) * (1 - ease(phase, 0.9, 1))
        return FilmClue(text: text, up: y > 145)
            .opacity(appear)
            .position(x: x, y: y + (y > 145 ? 10 : -10) * (1 - appear))
    }

    private func vote(_ index: Int) -> some View {
        let start = 0.04 + Double(index) * 0.14
        let travel = ease(phase, start, start + 0.32)
        let origin = [227.0, 131, 85][index]
        let end = [258.0, 229, 200][index]
        return Image(decorative: "film-vote").resizable()
            .frame(width: 26, height: 26)
            .overlay {
                Image(systemName: "checkmark").font(.system(size: 13, weight: .black))
                    .foregroundStyle(Palette.white)
            }
            .shadow(color: .black.opacity(0.5), radius: 2, y: 2)
            .opacity(ease(phase, 0, 0.09) * (1 - ease(phase, 0.85, 0.93)))
            .position(x: origin + (end - origin) * travel, y: 144)
    }
}
