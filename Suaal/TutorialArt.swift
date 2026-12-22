import Foundation

// The little films that show how each game is played. The people are plain
// coloured shapes with no faces, and stand for the players at home. `q` runs
// from 0 to 1 through one scene and `t` is the time. Each film is 340 by 290.

// ART

func ramp(_ q: Double, _ from: Double, _ to: Double) -> Double {
    let x: Double = max(0.0, min(1.0, (q - from) / (to - from)))
    return x * x * (3.0 - 2.0 * x)
}

/// A player: a round head on rounded shoulders.
func player(_ pen: Pen, _ px: Double, _ py: Double, _ s: Double, _ c: RGB) {
    let g = pen.at(px, py, s)
    g.oval(0.0, 46.0, 34.0, 8.0, rgb(0x05202B), 0.25)
    g.shape([-30, 44, -30, 18, -24, 6, -12, 0, 12, 0, 24, 6, 30, 18, 30, 44], 0.0, 0.0, 1.0, 1.0, c, 1.0)
    g.oval(0.0, -20.0, 19.0, 19.0, mix(c, rgb(0xFFFFFF), 0.30), 1.0)
}

func nameCard(_ pen: Pen, _ px: Double, _ py: Double, _ s: Double, _ turn: Double, _ text: String, _ c: RGB) {
    let g = pen.at(px, py, s)
    let wide = max(0.04, abs(turn))
    g.rect(-34.0 * wide, -23.0, 68.0 * wide, 46.0, 8.0, turn > 0.0 ? rgb(0xFFFFFF) : rgb(0x0D3F47), 1.0)
    g.outline([-34, -23, 34, -23, 34, 23, -34, 23], 0.0, 0.0, wide, 1.0, 3.0, rgb(0xC9A24B), 1.0)
    let size = min(17.0, 100.0 / Double(text.count))
    if turn > 0.6 { g.word(text, 0.0, 0.0, size, c, 1.0) }
    if turn < -0.6 { g.shape([0, -10, 8, 0, 0, 10, -8, 0], 0.0, 0.0, 1.0, 1.0, rgb(0xC9A24B), 1.0) }
}

func bubble(_ pen: Pen, _ px: Double, _ py: Double, _ w: Double, _ text: String, _ s: Double) {
    if s <= 0.02 { return }
    let g = pen.at(px, py, s)
    g.shape([-7, 14, 7, 14, 0, 26], 0.0, 0.0, 1.0, 1.0, rgb(0xFFFFFF), 1.0)
    g.rect(-w * 0.5, -17.0, w, 34.0, 13.0, rgb(0xFFFFFF), 1.0)
    g.word(text, 0.0, 0.0, 14.0, rgb(0x0F2A32), 1.0)
}

func dial(_ pen: Pen, _ px: Double, _ py: Double, _ s: Double, _ left: Double) {
    let g = pen.at(px, py, s)
    g.oval(0.0, 0.0, 24.0, 24.0, rgb(0xFFFFFF), 1.0)
    var p: [Double] = [0.0, 0.0]
    for i in 0..<25 {
        let q: Double = -1.5708 + Double(i) / 24.0 * 6.2832 * left
        p.append(cos(q) * 19.0)
        p.append(sin(q) * 19.0)
    }
    g.shape(p, 0.0, 0.0, 1.0, 1.0, left < 0.25 ? rgb(0xC4553B) : rgb(0xC9A24B), 1.0)
}

func backdrop(_ g: Pen, _ t: Double, _ top: RGB, _ low: RGB) {
    g.sky(340.0, 290.0, top, mix(top, low, 0.5), low)
    for i in 0..<22 {
        let n = Double(i)
        let nn = n * n
        g.oval(wrap(nn * 37.7 + n * 71.3, 340.0), wrap(n * 61.7 + nn * 5.3, 130.0), 1.2, 1.2, rgb(0xFFF3C4), 0.4 + 0.35 * sin(t * 1.6 + n))
    }
    dune(g, 340.0, 290.0, 232.0, 60.0, mix(low, rgb(0x05202B), 0.35))
}

func drawTutorial(_ game: String, _ step: Int, _ g: Pen, _ q: Double, _ t: Double) {
    let blue = rgb(0x4C8FD6)
    let red = rgb(0xE07A5F)
    let green = rgb(0x4DB58A)
    let gold = rgb(0xE2B955)
    let ink = rgb(0x0F2A32)
    let bob = sin(t * 2.4) * 2.0
    switch game {
    case "imposter":
        backdrop(g, t, rgb(0x151A44), rgb(0x3B4A8C))
        let colours = [blue, red, green, gold]
        for i in 0..<4 {
            let n = Double(i)
            let x = 50.0 + n * 80.0
            let odd = i == 2
            var y: Double = 190.0 + sin(t * 2.4 + n) * 2.0
            if step == 3 && odd { y -= ramp(q, 0.45, 0.6) * 26.0 }
            if step == 3 && odd { g.glow(x, y - 10.0, 80.0, gold, 0.9 * ramp(q, 0.45, 0.6)) }
            player(g, x, y, 0.95, colours[i])
            if step < 2 {
                let turn: Double = step == 0 ? cos((1.0 - ramp(q, 0.12 + n * 0.12, 0.34 + n * 0.12)) * 3.1416) : 1.0
                let lift = step == 1 && odd ? ramp(q, 0.15, 0.45) : 0.0
                let word = step == 1 && odd ? "'Umar" : (step == 0 && odd ? "?" : "Abu Bakr")
                if lift > 0.0 { g.glow(x, 104.0 - lift * 18.0, 74.0, gold, 0.8 * lift) }
                nameCard(g, x, 104.0 - lift * 18.0, 0.98 + lift * 0.28, turn, word, step == 1 && odd ? rgb(0xB23A2E) : ink)
            }
        }
        if step == 2 {
            bubble(g, 62.0, 116.0, 104.0, "The cave", ramp(q, 0.05, 0.2))
            bubble(g, 170.0, 74.0, 122.0, "A caliph", ramp(q, 0.3, 0.45))
            bubble(g, 246.0, 118.0, 118.0, "Um... strong?", ramp(q, 0.55, 0.7))
        }
        if step == 3 {
            for i in 0..<4 {
                if i != 2 {
                    let x = 50.0 + Double(i) * 80.0
                    let reach = ramp(q, 0.1, 0.3)
                    g.curve(x, 196.0, x + (210.0 - x) * 0.2, 172.0, x + (210.0 - x) * 0.42 * reach, 180.0, 8.0, mix(colours[i], rgb(0xFFFFFF), 0.3), reach)
                }
            }
            bubble(g, 210.0, 86.0, 92.0, "Caught!", ramp(q, 0.5, 0.65))
        }
    case "headsUp":
        backdrop(g, t, rgb(0x0B2E3A), rgb(0x1F7A82))
        let flip: Double = step == 2 ? ramp(q, 0.3, 0.5) : (step == 3 ? -ramp(q, 0.3, 0.5) : 0.0)
        let up: Double = step == 0 ? 1.0 - ramp(q, 0.15, 0.5) : 0.0
        let screen: RGB = step == 2 && q > 0.45 ? rgb(0x2F8F5B) : (step == 3 && q > 0.45 ? rgb(0xC4553B) : rgb(0x0D3F47))
        let label = step == 2 && q > 0.45 ? "Correct!" : (step == 3 && q > 0.45 ? "Pass" : "Zamzam")
        player(g, 104.0, 196.0, 1.7, blue)
        let px = 104.0 + abs(flip) * 8.0
        let py: Double = 116.0 + up * 112.0 + flip * 26.0
        let tall = 1.0 - abs(flip) * 0.35
        g.curve(64.0, 214.0, 40.0, 170.0, px - 44.0, py + 14.0, 13.0, mix(blue, rgb(0xFFFFFF), 0.3), 1.0)
        g.curve(146.0, 214.0, 170.0, 170.0, px + 44.0, py + 14.0, 13.0, mix(blue, rgb(0xFFFFFF), 0.3), 1.0)
        let phone = g.at(px, py, 1.0)
        phone.rect(-54.0, -30.0 * tall, 108.0, 60.0 * tall, 9.0, rgb(0x05202B), 1.0)
        phone.rect(-49.0, -25.0 * tall, 98.0, 50.0 * tall, 6.0, screen, 1.0)
        phone.word(label, 0.0, 0.0, 19.0, rgb(0xFFFFFF), 1.0)
        if step >= 2 {
            let way = step == 2 ? 1.0 : -1.0
            let ay: Double = 116.0 + way * 10.0 + way * sin(t * 6.0) * 5.0
            g.shape([-12, -8, 12, -8, 0, 12], 188.0, ay, 1.0, way, gold, 1.0)
        }
        player(g, 238.0, 214.0 + bob, 0.95, red)
        player(g, 300.0, 208.0 - bob, 0.95, green)
        if step == 1 {
            bubble(g, 232.0, 128.0, 104.0, "It's water", ramp(q, 0.08, 0.22))
            bubble(g, 272.0, 78.0, 112.0, "In Makkah", ramp(q, 0.4, 0.55))
        }
        if step == 2 && q > 0.45 { bubble(g, 270.0, 120.0, 72.0, "Yes!", ramp(q, 0.45, 0.6)) }
    case "charades":
        backdrop(g, t, rgb(0x34143C), rgb(0x9C4A5A))
        if step == 0 {
            player(g, 170.0, 206.0, 1.5, gold)
            nameCard(g, 170.0, 104.0, 1.9, cos((1.0 - ramp(q, 0.2, 0.5)) * 3.1416), "Suhoor", ink)
        }
        if step == 1 {
            // Someone sleepy, eating.
            let nod = max(0.0, sin(t * 1.6)) * 12.0
            let bite: Double = 0.5 + 0.5 * sin(t * 3.4)
            g.shape([-34, 44, -34, 14, -24, 2, 24, 2, 34, 14, 34, 44], 110.0, 176.0, 1.3, 1.3, gold, 1.0)
            g.oval(110.0 + nod * 0.6, 142.0 + nod, 27.0, 27.0, mix(gold, rgb(0xFFFFFF), 0.3), 1.0)
            g.curve(146.0, 200.0, 178.0, 206.0 - bite * 10.0, 150.0 - bite * 10.0, 204.0 - bite * 46.0, 12.0, mix(gold, rgb(0xFFFFFF), 0.3), 1.0)
            g.oval(110.0, 236.0, 40.0, 9.0, rgb(0xFFFFFF), 1.0)
            g.oval(110.0, 232.0, 24.0, 7.0, rgb(0xC98A4A), 1.0)
            player(g, 248.0, 214.0 + bob, 0.95, blue)
            player(g, 304.0, 210.0 - bob, 0.95, green)
            bubble(g, 262.0, 122.0, 92.0, "Eating?", ramp(q, 0.25, 0.4))
        }
        if step == 2 {
            g.rect(42.0, 44.0, 190.0, 176.0, 14.0, rgb(0xFFFFFF), 1.0)
            g.outline([42, 44, 232, 44, 232, 220, 42, 220], 0.0, 0.0, 1.0, 1.0, 4.0, gold, 1.0)
            // A lantern draws itself.
            let line: [Double] = [137, 66, 137, 84, 112, 104, 162, 104, 152, 176, 122, 176, 112, 104, 137, 84, 162, 104, 137, 104, 137, 176, 112, 190, 162, 190]
            let count = 12.0
            let done = ramp(q, 0.05, 0.9) * count
            var hx = line[0]
            var hy = line[1]
            for i in 0..<12 {
                let part = max(0.0, min(1.0, done - Double(i)))
                if part > 0.0 {
                    let x1 = line[i * 2]
                    let y1 = line[i * 2 + 1]
                    hx = x1 + (line[i * 2 + 2] - x1) * part
                    hy = y1 + (line[i * 2 + 3] - y1) * part
                    g.curve(x1, y1, x1, y1, hx, hy, 5.0, rgb(0x0D3F47), 1.0)
                }
            }
            g.curve(hx, hy, hx + 14.0, hy - 16.0, hx + 28.0, hy - 32.0, 8.0, gold, 1.0)
            player(g, 288.0, 214.0 + bob, 0.95, blue)
            bubble(g, 282.0, 118.0, 88.0, "Lantern!", ramp(q, 0.78, 0.9))
        }
        if step == 3 {
            player(g, 70.0, 212.0, 1.1, gold)
            player(g, 178.0, 214.0 - ramp(q, 0.45, 0.6) * 12.0, 1.0, blue)
            player(g, 240.0, 210.0 - ramp(q, 0.45, 0.6) * 16.0, 1.0, green)
            player(g, 300.0, 214.0 - ramp(q, 0.45, 0.6) * 10.0, 1.0, red)
            dial(g, 70.0, 90.0, 1.5, max(0.06, 1.0 - min(q, 0.5) * 1.7))
            bubble(g, 222.0, 118.0, 108.0, "Suhoor!", ramp(q, 0.4, 0.52))
            if q > 0.55 { g.word("+1", 70.0, 148.0 - ramp(q, 0.55, 0.85) * 12.0, 30.0, gold, 1.0) }
        }
    case "guessWho":
        backdrop(g, t, rgb(0x0B2247), rgb(0x2E6AA0))
        let names = ["Bilal", "'Umar", "Khadijah", "'Ali", "Talhah", "Fatimah"]
        let gone = [false, true, true, true, false, true]
        for i in 0..<6 {
            let n = Double(i)
            let row = floor(n / 3.0)
            let x = 74.0 + wrap(n, 3.0) * 96.0
            let y = 66.0 + row * 66.0
            var turn = 1.0
            var a = 1.0
            if step == 0 { turn = cos((1.0 - ramp(q, 0.05 + n * 0.07, 0.3 + n * 0.07)) * 3.1416) }
            if step == 2 && gone[i] { a = 1.0 - ramp(q, 0.15 + n * 0.08, 0.35 + n * 0.08) }
            if step == 3 && i != 0 { a = 0.0 }
            if step == 3 && i == 0 {
                let go = ramp(q, 0.1, 0.4)
                g.glow(74.0 + go * 96.0, 66.0 + go * 40.0, 110.0, gold, go)
                nameCard(g, 74.0 + go * 96.0, 66.0 + go * 40.0, 1.15 + go * 0.8, 1.0, names[i], ink)
            } else if a > 0.03 {
                nameCard(g, x, y + (1.0 - a) * 90.0, 1.15 * (0.4 + 0.6 * a), turn, names[i], ink)
            }
        }
        player(g, 60.0, 236.0 + bob, 0.95, red)
        if step == 1 {
            bubble(g, 176.0, 196.0, 176.0, "Did they call the adhan?", ramp(q, 0.1, 0.25))
            if q > 0.5 {
                let s = ramp(q, 0.5, 0.62)
                g.oval(282.0, 226.0, 30.0 * s, 30.0 * s, rgb(0x2F8F5B), 1.0)
                g.word("Yes", 282.0, 226.0, 20.0 * s, rgb(0xFFFFFF), 1.0)
            }
        }
        if step == 3 { bubble(g, 136.0, 212.0, 96.0, "It's Bilal!", ramp(q, 0.4, 0.55)) }
    default:
        backdrop(g, t, rgb(0x2A1030), rgb(0x7A2E48))
        let mine: Double = step == 0 ? 0.0 : (step == 1 ? ramp(q, 0.3, 0.6) * 0.62 : 0.62 + ramp(q, 0.1, 0.4) * 0.30)
        let theirs: Double = step == 0 ? 0.0 : (step == 1 ? ramp(q, 0.6, 0.85) * 0.40 : 0.40 + ramp(q, 0.1, 0.4) * 0.24)
        let win = step == 2 ? ramp(q, 0.45, 0.6) : 0.0
        g.glow(70.0, 180.0, 100.0, gold, win)
        player(g, 70.0, 206.0 - win * 16.0, 1.25, blue)
        player(g, 270.0, 206.0, 1.25, red)
        for k in 0..<2 {
            let x = k < 1 ? 24.0 : 304.0
            let v = k < 1 ? mine : theirs
            g.rect(x - 6.0, 60.0, 12.0, 170.0, 6.0, rgb(0xFFFFFF), 0.2)
            g.rect(x - 6.0, 230.0 - 170.0 * v, 12.0, 170.0 * v, 6.0, k < 1 ? blue : red, 1.0)
        }
        if step < 2 {
            let s = step == 0 ? ramp(q, 0.05, 0.25) : 1.0
            let c = g.at(170.0, 92.0, s)
            c.rect(-92.0, -58.0, 184.0, 116.0, 14.0, rgb(0xFFFFFF), 1.0)
            c.word("Who built the Ark?", 0.0, -36.0, 15.0, ink, 1.0)
            for i in 0..<2 {
                let right = step == 1 && i == 0 && q > 0.3
                c.rect(-76.0, -18.0 + Double(i) * 34.0, 152.0, 27.0, 9.0, right ? rgb(0x2F8F5B) : rgb(0xE1EFF0), 1.0)
                c.word(i == 0 ? "Nuh" : "Musa", 0.0, -4.5 + Double(i) * 34.0, 14.0, right ? rgb(0xFFFFFF) : ink, 1.0)
            }
        }
        if step == 0 { dial(g, 170.0, 200.0, 1.1, 1.0 - q * 0.3) }
        if step == 1 {
            dial(g, 170.0, 200.0, 1.1, 0.7 - q * 0.4)
            if q > 0.32 { g.word("+92", 72.0, 276.0 - ramp(q, 0.32, 0.6) * 10.0, 24.0, gold, 1.0) }
            if q > 0.62 { g.word("+58", 268.0, 276.0 - ramp(q, 0.62, 0.85) * 10.0, 24.0, rgb(0xFFFFFF), 1.0) }
        }
        if step == 2 {
            g.shape([-26, 14, -32, -18, -14, -4, 0, -26, 14, -4, 32, -18, 26, 14], 70.0, 140.0 - win * 16.0, win, win, gold, 1.0)
            g.word("You win!", 170.0, 96.0, 34.0 * win + 1.0, rgb(0xFFFFFF), win)
        }
    }
}
