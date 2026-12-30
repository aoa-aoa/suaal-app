import SwiftUI

struct FilmCharades: View {
    let step: Int
    let phase: Double

    var body: some View {
        ZStack {
            Image(decorative: "film-kitchen").resizable()
            switch step {
            case 0:
                secret
            case 1:
                breakfast
            default:
                sketch
            }
        }
    }

    private var secret: some View {
        let turn = ease(phase, 0.02, 0.35) - ease(phase, 0.84, 0.98)
        return FilmPhone(landscape: true, back: turn < 0.5) {
            VStack(spacing: 4) {
                Image(systemName: "lock.fill").font(.system(size: 19)).foregroundStyle(Palette.gold)
                Text("Suhoor").font(.custom(FontName.display, fixedSize: 41))
                    .foregroundStyle(Palette.white)
            }
        }
        .frame(width: 231, height: 119)
        .rotation3DEffect(.degrees(180 * (turn < 0.5 ? turn : turn - 1)), axis: (0, 1, 0), perspective: 0.48)
        .opacity(ease(phase, 0, 0.07) * (1 - ease(phase, 0.94, 1)))
        .position(x: 170, y: 156 + 24 * (1 - turn))
    }

    private var breakfast: some View {
        let set = ease(phase, 0, 0.2) * (1 - ease(phase, 0.9, 1))
        let scoop = ease(phase, 0.17, 0.59)
        let guess = ease(phase, 0.48, 0.68)
        return ZStack {
            Image(decorative: "film-bowl").resizable()
                .frame(width: 150, height: 114)
                .shadow(color: .black.opacity(0.38), radius: 4, y: 4)
                .position(x: 102, y: 198)
            Image(decorative: "film-dates").resizable()
                .frame(width: 116, height: 83)
                .shadow(color: .black.opacity(0.38), radius: 4, y: 4)
                .position(x: 252, y: 221)
            Image(decorative: "film-spoon").resizable()
                .frame(width: 108, height: 28)
                .rotationEffect(.degrees(-28 + 22 * scoop))
                .shadow(color: .black.opacity(0.35), radius: 3, y: 4)
                .position(x: 134 - scoop * 13, y: 153 - scoop * 51)
            FilmClue(text: "Eating?", tint: Palette.green, size: 21)
                .opacity(guess)
                .position(x: 250, y: 145 - 25 * guess)
        }
        .offset(y: 18 * (1 - set))
        .opacity(set)
    }

    private var sketch: some View {
        let finish = step == 3 ? ease(phase, 0.0, 0.23) : 0
        let guess = step == 3 ? ease(phase, 0.42, 0.62) : 0
        return ZStack {
            Image(decorative: "film-card").resizable()
                .frame(width: 197, height: 218)
                .shadow(color: .black.opacity(0.45), radius: 5, y: 4)
                .overlay { LanternSketch(progress: step == 2 ? ease(phase, 0.1, 0.77) : 1) }
                .rotationEffect(.degrees(-5 + 2 * finish))
                .scaleEffect(1 - 0.15 * finish)
                .position(x: 170 - finish * 67, y: 164 - 2 * finish)
                .opacity(step == 2 ? ease(phase, 0, 0.11) : 1)
            if step == 3 {
                timer.opacity(ease(finish, 0.55, 1))
                FilmClue(text: "Lantern!", tint: Palette.right, size: 21)
                    .opacity(guess).position(x: 260, y: 118 - 15 * guess)
            }
        }
        .opacity(step == 3 ? 1 - ease(phase, 0.89, 1) : 1)
    }

    private var timer: some View {
        let tick = ease(phase, 0.1, 0.61)
        return Image(decorative: "film-timer").resizable()
            .frame(width: 105, height: 116)
            .shadow(color: .black.opacity(0.4), radius: 4, y: 4)
            .overlay {
                ZStack {
                    Circle().trim(from: tick * 0.88, to: 1)
                        .stroke(Palette.wrong, lineWidth: 5)
                        .rotationEffect(.degrees(-90))
                        .frame(width: 50, height: 50)
                    Capsule().fill(Palette.night)
                        .frame(width: 4, height: 27)
                        .offset(y: -13)
                        .rotationEffect(.degrees(tick * 317))
                    Circle().fill(Palette.night).frame(width: 9, height: 9)
                }
                .offset(y: 6)
            }
            .position(x: 262, y: 205)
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
            stroke.stroke(Palette.green, style: StrokeStyle(lineWidth: 5, lineCap: .round, lineJoin: .round))
            if let tip = stroke.currentPoint {
                Image(systemName: "pencil")
                    .font(.system(size: 46, weight: .bold))
                    .foregroundStyle(Palette.goldDeep)
                    .position(x: tip.x + 18, y: tip.y - 18)
                    .opacity(1 - ease(progress, 0.94, 1))
            }
        }
        .frame(width: 148, height: 165)
    }
}
