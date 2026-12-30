import SwiftUI

/// The painted phone rotates separately from the type on its glass.
struct FilmPhone<Screen: View>: View {
    var landscape = false
    var back = false
    @ViewBuilder var screen: () -> Screen

    var body: some View {
        GeometryReader { proxy in
            let size = proxy.size
            Image(decorative: back ? "film-leather" : "film-phone")
                .resizable()
                .frame(width: landscape ? size.height : size.width, height: landscape ? size.width : size.height)
                .rotationEffect(.degrees(landscape ? -90 : 0))
                .position(x: size.width / 2, y: size.height / 2)
                .shadow(color: .black.opacity(0.48), radius: 5, y: 5)
            if !back {
                screen().frame(width: size.width, height: size.height)
            }
        }
    }
}

struct FilmTilt: View {
    let step: Int
    let phase: Double

    var body: some View {
        let lower = step == 3 ? ease(phase, 0.9, 1) : 0
        let raise = step == 0 ? ease(phase, 0.04, 0.59) : 1 - lower
        let direction = step == 2 ? 1.0 : -1.0
        let tilt = step < 2 ? 0 : ease(phase, 0.16, 0.51) - ease(phase, 0.51, 0.7) * 0.6 - ease(phase, 0.85, 0.95) * 0.4
        let flash = step < 2 ? 0 : ease(phase, 0.39, 0.52) * (1 - ease(phase, 0.85, 0.94))
        let move = step == 2 ? 62.0 : -44.0
        ZStack {
            Image(decorative: "film-sitting").resizable()
            FilmPhone(landscape: true) {
                ZStack {
                    RoundedRectangle(cornerRadius: 18)
                        .fill(step == 2 ? Palette.right : Palette.wrong)
                        .padding(9)
                        .opacity(flash)
                    Text(verbatim: flash < 0.5 ? "Zamzam" : (step == 2 ? "Correct!" : "Pass"))
                        .font(.custom(FontName.display, fixedSize: 44))
                        .foregroundStyle(Palette.white)
                        .opacity(abs(1 - 2 * flash))
                        .offset(y: step == 0 ? -10 * raise * (1 - ease(phase, 0.89, 1)) : 0)
                    if step == 0 {
                        Text("Screen facing out")
                            .font(.system(size: 17, weight: .bold, design: .rounded))
                            .foregroundStyle(Palette.gold)
                            .offset(y: 28)
                            .opacity(ease(phase, 0.31, 0.57) * (1 - ease(phase, 0.89, 1)))
                    }
                }
            }
            .frame(width: 228, height: 114)
            .rotation3DEffect(.degrees(-direction * 64 * tilt), axis: (1, 0, 0), perspective: 0.75)
            .rotationEffect(.degrees(-12 * (1 - raise)))
            .scaleEffect(0.73 + raise * 0.27)
            .position(x: 170, y: 223 - raise * 126 + move * tilt)
            if step == 1 {
                clue("It's water", x: 81, delay: 0.05, tint: Palette.goldDeep)
                clue("In Makkah", x: 256, delay: 0.32, tint: Palette.wrong)
            } else if step > 1 {
                let arrow = ease(phase, 0.03, 0.23) * (1 - ease(phase, 0.85, 0.93))
                Image(systemName: step == 2 ? "arrow.down" : "arrow.up")
                    .font(.system(size: 35, weight: .black))
                    .foregroundStyle(Palette.night)
                    .frame(width: 56, height: 56)
                    .background(Palette.gold, in: Circle())
                    .shadow(radius: 4, y: 3)
                    .opacity(arrow)
                    .position(x: 170, y: 218 + direction * (tilt * 25 - 9))
            }
        }
    }

    private func clue(_ text: String, x: Double, delay: Double, tint: Color) -> some View {
        let show = ease(phase, delay, delay + 0.24) * (1 - ease(phase, 0.88, 1))
        return FilmClue(text: text, tint: tint, size: 20)
            .opacity(show)
            .position(x: x, y: 231 - 43 * show)
    }
}

struct FilmBattle: View {
    let step: Int
    let phase: Double

    var body: some View {
        let entrance = step == 0 ? ease(phase, 0.03, 0.48) : (step == 2 ? 1 - ease(phase, 0.88, 1) : 1)
        let result = step == 2 ? ease(phase, 0.1, 0.61) : 0
        ZStack {
            Image(decorative: "film-street").resizable()
            ForEach(0..<2) { side in
                phone(left: side == 0, entrance: entrance, result: result)
            }
        }
    }

    private func phone(left: Bool, entrance: Double, result: Double) -> some View {
        let sign = left ? -1.0 : 1.0
        let start = left ? 0.08 : 0.45
        let answer = step == 0 ? 0 : (step == 2 ? 1 : ease(phase, start, start + 0.28))
        let points = left ? 92 : 58
        let light = left ? Palette.gold : Color(hex: 0xA4DAD6)
        return FilmPhone {
            ZStack {
                RoundedRectangle(cornerRadius: 20)
                    .fill(light.opacity(0.33))
                    .mask(alignment: .bottom) {
                        Rectangle().frame(height: 201 * answer * Double(points) / 100)
                    }
                    .padding(7)
                VStack(spacing: 12) {
                    Text("A question")
                        .font(.system(size: 19, weight: .bold, design: .serif))
                        .foregroundStyle(Palette.white)
                    choice("The answer", selected: answer)
                    choice("Not this one", selected: 0)
                }
                .opacity(ease(entrance, 0.48, 0.88) * (1 - ease(result, 0, 0.37)))
                .offset(y: -7 - 17 * answer)
                VStack(spacing: 6) {
                    if left {
                        Image(systemName: "trophy.fill")
                            .font(.system(size: 42))
                            .foregroundStyle(Palette.gold)
                    }
                    Text(left ? "You win!" : "Rival")
                        .font(.custom(FontName.display, fixedSize: left ? 28 : 25))
                        .foregroundStyle(Palette.white)
                }
                .shadow(color: .black.opacity(0.6), radius: 3, y: 1)
                .offset(y: -27)
                .opacity(ease(result, 0.39, 0.9))
                Text(verbatim: "+" + String(points))
                    .font(.system(size: 30, weight: .heavy, design: .rounded))
                    .foregroundStyle(light)
                    .shadow(color: .black, radius: 3, y: 2)
                    .opacity(ease(answer, 0.15, 0.7))
                    .offset(y: 79 - answer * 16 - result * 18)
            }
        }
        .frame(width: 138, height: 218)
        .rotation3DEffect(.degrees(sign * (30 - 24 * entrance)), axis: (0, 1, 0), perspective: 0.35)
        .rotationEffect(.degrees(sign * (6 - 4 * entrance)))
        .shadow(color: light.opacity(left ? result : 0), radius: 10)
        .scaleEffect(0.75 + 0.25 * entrance - sign * 0.06 * result)
        .opacity(ease(entrance, 0, 0.4))
        .position(x: 170 + sign * (78 + 8 * (1 - entrance)), y: 180 - 27 * entrance + sign * 15 * result)
    }

    private func choice(_ text: String, selected: Double) -> some View {
        Text(verbatim: text)
            .font(.system(size: 16, weight: .bold, design: .rounded))
            .foregroundStyle(selected > 0.4 ? Palette.white : Palette.night)
            .frame(width: 110, height: 32)
            .background(selected > 0.4 ? Palette.right : Palette.white, in: RoundedRectangle(cornerRadius: 8))
            .scaleEffect(1 - 0.06 * sin(selected * .pi))
    }
}
