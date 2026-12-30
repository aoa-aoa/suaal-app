import SwiftUI

struct FilmBoard: View {
    let step: Int
    let phase: Double
    private let names = ["'Umar", "Bilal", "Khadijah", "'Ali", "Talhah", "Fatimah"]

    var body: some View {
        ZStack {
            Image(decorative: "film-board").resizable()
            ForEach(names.indices, id: \.self) { index in
                tile(index)
            }
            switch step {
            case 0:
                let pick = ease(phase, 0.15, 0.58)
                FilmCard(name: "?", size: 29)
                    .frame(width: 88, height: 50)
                    .rotationEffect(.degrees(-10 + 10 * pick))
                    .opacity(pick * (1 - ease(phase, 0.89, 1)))
                    .position(x: 126 + 44 * pick, y: 44)
            case 1, 2:
                let ask = step == 1 ? ease(phase, 0, 0.18) : 1 - ease(phase, 0.76, 0.99)
                let yes = step == 1 ? ease(phase, 0.4, 0.61) : ask
                FilmClue(text: "Did they call the adhan?", size: 17)
                    .opacity(ask).position(x: 133, y: 52 - 13 * ask)
                FilmClue(text: "Yes", tint: Palette.right, size: 19)
                    .opacity(yes).position(x: 287, y: 50 - 11 * yes)
            default:
                let guess = ease(phase, 0.38, 0.62) * (1 - ease(phase, 0.85, 0.95))
                FilmClue(text: "It's Bilal!", tint: Palette.right, size: 23)
                    .opacity(guess).position(x: 170, y: 60 - 14 * guess)
            }
        }
    }

    private func tile(_ index: Int) -> some View {
        let opening = 0.02 + Double(index) * 0.07
        let closing = [0.20, 0, 0.03, 0.36, 0.59, 0.48][index]
        let open = step == 0 ? ease(phase, opening, opening + 0.22) : 1
        let folded = index == 1 || step < 2 ? 0 : (step == 3 ? 1 : ease(phase, closing, closing + 0.2))
        let reset = step == 3 ? ease(phase, 0.86, 1) : 0
        let reveal = index == 1 && step == 3 ? ease(phase, 0.11, 0.55) * (1 - reset) : 0
        let hinge = 1 - open + folded + (index == 1 ? reset : 0)
        let x = 71.0 + 99 * Double(index % 3)
        let y = index < 3 ? 150.0 : 233.0
        return FilmCard(name: names[index], size: names[index].count > 6 ? 15.5 : 17, faceUp: hinge < 0.52)
            .frame(width: 92, height: 57)
            .rotation3DEffect(.degrees(81 * hinge), axis: (1, 0, 0), anchor: .bottom, perspective: 0.22)
            .brightness(-0.15 * hinge)
            .opacity(1 - 0.85 * ease(hinge, 0.83, 1))
            .shadow(color: Palette.gold.opacity(reveal), radius: 14)
            .scaleEffect(1 + reveal * 0.95)
            .position(x: x, y: y + 19 * reveal)
            .zIndex(reveal)
    }
}
