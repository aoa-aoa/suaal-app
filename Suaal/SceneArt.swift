import Foundation

// The cartoon art: Medina at different times of day, and Sami.
// Buildings, palms and water only. No people are ever drawn.

let logoBody: [Double] = [
    7, 19, 7, 20.2, 6.6, 23, 6.6, 25.2, 7, 27.3, 7.9, 30, 8.1, 30.1, 9.4, 28.3, 11, 26.5, 13.8, 24.1, 15.8, 21.2, 18.4, 17.9, 21.4, 14.8, 24.2, 12.3, 27.2, 10.4, 30.7, 8.8, 34.2, 7.6, 38, 6.8, 42.2, 6.3, 46.6, 6.2, 50.3, 6.5, 53.5, 7.2, 55.5, 7.7, 57.1, 9.5, 58.6, 11.6, 59.8, 14, 60.8, 16.7, 61.4, 19.7, 61.6, 22.8, 61.3, 26, 60.4, 29.3, 59, 32.1, 57.2, 34.6, 55, 36.8, 52, 39.2, 48.4, 41.4, 44.3, 43.4, 39.1, 45.6, 33, 47.7, 27.5, 49.7, 22, 52, 17, 54.5, 12.9, 57.1, 9.6, 59.9, 7.1, 62.8, 5.3, 65.8, 4.1, 69.1, 3.6, 72.6, 3.7, 76.1, 4.5, 80, 6, 83.3, 8.1, 86.4, 10.9, 89.2, 14.3, 91.9, 18.3, 94.5, 23.3, 97.2, 28.1, 99.3, 33, 100.9, 38, 101.8, 43.5, 102.2, 49.2, 102, 54.8, 101.1, 60.2, 99.5, 65.3, 97.1, 69.3, 94.3, 72.2, 91.2, 74.3, 87.6, 75.6, 83.4, 76.2, 79, 76.2, 75.5, 75.4, 71.2, 74.1, 67.6, 72.1, 63.9, 71.9, 64, 71.9, 66.4, 71.3, 69.6, 70.3, 72.6, 68.5, 76.2, 66.3, 79.8, 64, 82.8, 60.8, 86.1, 57.5, 88.8, 53.7, 91.3, 49.5, 93.2, 45.3, 94.5, 41.1, 95.3, 36.6, 95.7, 32.2, 95.8, 27.8, 95.4, 23.9, 94.7, 20.3, 93.6, 18.6, 91.7, 16.7, 89, 15.4, 86, 14.6, 82.6, 14.4, 79.5, 14.8, 76.3, 15.7, 73, 17.3, 69.9, 19.4, 67.1, 21.9, 64.7, 25.3, 62.3, 29, 60.1, 33.1, 58.2, 38.6, 55.9, 43.2, 54.2, 49.2, 52.2, 54.7, 49.9, 59.7, 47.4, 63.6, 45, 66.8, 42.2, 69.1, 39.5, 70.9, 36.5, 72, 32.7, 72.4, 28.9, 72.2, 25.4, 71.4, 21.9, 70, 18.6, 68, 15.4, 65.4, 12.4, 62.1, 9.8, 57.4, 6.7, 52, 3.8, 47.3, 1.8, 42.8, 0.6, 38, -0.1, 33.1, -0.2, 28.2, 0.3, 23.4, 1.3, 19, 2.9, 15, 5, 11.6, 7.6, 9.3, 10.2, 7.9, 13, 7.2, 15.9,
]
let logoDiamond: [Double] = [39, 112, 46, 119.5, 39, 127, 32, 119.5]

// ART (kept to plain maths so it can be previewed outside Xcode)

func key(_ stops: [Int], _ d: Double) -> RGB {
    let c = min(2.999, max(0.0, d))
    let i = Int(floor(c))
    return mix(rgb(stops[i]), rgb(stops[i + 1]), c - floor(c))
}

func wrap(_ v: Double, _ span: Double) -> Double {
    return v - floor(v / span) * span
}

func drawScene(_ pen: Pen, _ fullW: Double, _ fullH: Double, _ t: Double, _ day: Double, _ shift: Double, _ horizon: Double, _ moonX: Double = 0.78, _ moonY: Double = 0.17, _ fixed: Bool = false) {
    let u = min(min(fullW, 520.0) / 390.0, fullH / 300.0)
    let g = pen.at(0.0, 0.0, u)
    let W = fullW / u
    let H = fullH / u
    let base = H * horizon
    let dark = max(0.0, 1.0 - day)
    g.sky(W, base + 20.0, key([0x03111C, 0x0A3042, 0x1C6577, 0x0C3345], day), key([0x072B39, 0x1C5F6D, 0x55A3AB, 0x2B6A78], day), key([0x114C57, 0x79B2AD, 0xC3E1DC, 0xD8BC8E], day))

    // Stars fade out as the sun comes up.
    for i in 0..<46 {
        let n = Double(i)
        let nn = n * n
        let spread: Double = nn * 37.7 + n * 71.3
        let sx = wrap(spread - shift * 6.0, W)
        let sy: Double = wrap(n * 61.7 + nn * 5.3, base * 0.72)
        let sr = 0.7 + wrap(n, 3.0) * 0.45
        let beat: Double = t * 1.6 + n * 1.9
        let tw = 0.55 + 0.45 * sin(beat)
        g.oval(sx, sy, sr, sr, rgb(0xFBE9B8), dark * tw)
    }
    // On a page with words over the sky, the sun and moon both keep to the
    // same clear spot. Otherwise the sun climbs as the day goes on.
    if dark > 0.02 && !(fixed && day > 0.3) {
        let mx: Double = W * moonX - shift * 8.0
        let my = base * moonY
        g.glow(mx, my, 90.0, rgb(0xFBE9B8), 0.30 * dark)
        crescent(g, mx, my, 23.0, rgb(0xFBE9B8), dark)
    }
    if day > 0.3 {
        let up = min(1.0, (day - 0.3) / 1.4)
        let down = max(0.0, day - 2.0)
        let ox: Double = fixed ? W * moonX : W * 0.22 + W * 0.18 * day
        let sunHeight: Double = 0.98 - 0.74 * up + 0.50 * down
        let oy = base * (fixed ? moonY : sunHeight)
        g.glow(ox, oy, 170.0, rgb(0xFFE9B8), 0.45)
        g.oval(ox, oy, 20.0, 20.0, rgb(0xFBE6B4), 0.95)
    }

    // Clouds drift all the time.
    let cloudAlpha = 0.14 + 0.26 * min(1.0, day)
    for i in 0..<5 {
        let n = Double(i)
        let speed = 3.0 + n
        let start: Double = n * 137.0 + t * speed
        let cx: Double = wrap(start - shift * 22.0, W + 160.0) - 80.0
        let cy: Double = base * (0.10 + 0.105 * wrap(n * 2.0, 5.0))
        cloud(g, cx, cy, 0.7 + 0.14 * n, cloudAlpha)
    }

    // Uhud, far behind the city.
    let far = key([0x0F3F4B, 0x4F8A90, 0x8FC3C4, 0x5B8C90], day)
    let near = key([0x0C3642, 0x3E7880, 0x74AFB2, 0x46777D], day)
    ridge(g, W, base, shift * 14.0, 96.0, 0.011, far, 1.0)
    ridge(g, W, base, shift * 24.0 + 300.0, 62.0, 0.017, near, 1.0)

    // Birds.
    if day > 0.5 {
        for i in 0..<5 {
            let n = Double(i)
            let start: Double = t * 16.0 + n * 25.0
            let bx: Double = wrap(start - shift * 40.0, W + 120.0) - 60.0
            let bounce = sin(t + n) * 5.0
            let by: Double = base * 0.36 + n * 7.0 + bounce
            let f: Double = sin(t * 7.0 + n) * 4.0
            g.curve(bx - 8.0, by - f, bx - 3.0, by - 3.0, bx, by, 2.0, rgb(0x05202B), 0.55)
            g.curve(bx, by, bx + 3.0, by - 3.0, bx + 8.0, by - f, 2.0, rgb(0x05202B), 0.55)
        }
    }

    // The city repeats sideways so it never runs out while you swipe.
    let wall = key([0x1A4B57, 0x5F979C, 0xB4D5D3, 0x7BA3A3], day)
    let shade = key([0x133D49, 0x47808A, 0x8DBBBC, 0x5D888C], day)
    let lit: Double = 0.25 + 0.75 * max(dark, max(0.0, day - 2.2))
    let span = 760.0
    let cityX = 0.0 - shift * 70.0
    for k in 0..<4 {
        let x0: Double = wrap(cityX, span) + (Double(k) - 1.0) * span
        let farLeft = 0.0 - span - 80.0
        if x0 < W + 80.0 && x0 > farLeft {
            for i in 0..<12 {
                let n = Double(i)
                let bw = (44.0 + wrap(n * 23.0, 26.0))
                let bh = (36.0 + wrap(n * 31.0, 44.0))
                house(g, x0 + n * 64.0, base + 8.0, bw, bh, i, wall, shade, lit)
            }
            mosque(g, x0 + 196.0, base + 10.0, wall, shade, lit)
        }
    }

    // Palms sway in front of the houses.
    let leaf = key([0x0A3840, 0x155058, 0x1F6D70, 0x174D55], day)
    let trunk = key([0x0E333C, 0x23525A, 0x356D72, 0x274F57], day)
    for i in 0..<9 {
        let n = Double(i)
        let px: Double = wrap(n * 118.0 - shift * 120.0, 1062.0) - 90.0
        palm(g, px, base + 24.0, (0.82 + wrap(n * 0.31, 0.42)), t + n * 1.3, leaf, trunk)
    }

    // Low dunes in front.
    let sandA = key([0x0E3A46, 0x3B757D, 0x7FB2B3, 0x4C7D83], day)
    let sandB = key([0x092C38, 0x2A616A, 0x5F999C, 0x35666E], day)
    dune(g, W, H, base + 9.0, shift * 150.0, sandA)
    dune(g, W, H, base + 54.0, shift * 215.0 + 120.0, sandB)
}

func crescent(_ g: Pen, _ x: Double, _ y: Double, _ r: Double, _ c: RGB, _ a: Double) {
    var p: [Double] = []
    for i in 0..<41 {
        let q: Double = 0.87 + 4.54 * Double(i) / 40.0
        p.append(cos(q))
        p.append(sin(q))
    }
    for i in 0..<21 {
        let q = 3.14159 * Double(i) / 20.0
        p.append(0.643 - 0.98 * sin(q))
        p.append(0.0 - 0.766 * cos(q))
    }
    g.shape(p, x, y, r, r, c, a)
}

func cloud(_ pen: Pen, _ px: Double, _ py: Double, _ s: Double, _ a: Double) {
    let g = pen.at(px, py, s)
    let c = rgb(0xEAF6F6)
    g.rect(-46.0, 0.0, 92.0, 5.0, 2.5, c, a * 0.55)
    g.rect(-24.0, -8.0, 62.0, 5.0, 2.5, c, a * 0.40)
}

func ridge(_ pen: Pen, _ W: Double, _ base: Double, _ off: Double, _ h: Double, _ f: Double, _ c: RGB, _ a: Double) {
    let g = pen
    var p: [Double] = [0.0, base + 30.0]
    for i in 0..<61 {
        let x = W * Double(i) / 60.0
        let q = (x + off) * f
        let big = 0.30 * sin(q)
        let middle: Double = 0.14 * sin(q * 2.7 + 1.0)
        let small = 0.05 * sin(q * 6.1)
        let height: Double = 0.52 + big + middle + small
        let y = base - h * height
        p.append(x)
        p.append(y)
    }
    p.append(W)
    p.append(base + 30.0)
    g.shape(p, 0.0, 0.0, 1.0, 1.0, c, a)
}

func dune(_ pen: Pen, _ W: Double, _ H: Double, _ y0: Double, _ off: Double, _ c: RGB) {
    let g = pen
    var p: [Double] = [0.0, H + 4.0]
    for i in 0..<51 {
        let x = W * Double(i) / 50.0
        let q = (x + off)
        p.append(x)
        let slow = 8.0 * sin(q * 0.013)
        let quick: Double = 4.0 * sin(q * 0.031 + 1.4)
        p.append(y0 + slow + quick)
    }
    p.append(W)
    p.append(H + 4.0)
    g.shape(p, 0.0, 0.0, 1.0, 1.0, rgb(0x082219), 0.10)
    g.shape(p, 0.0, 3.0, 1.0, 1.0, c, 1.0)
}

func arch(_ g: Pen, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ c: RGB, _ a: Double) {
    g.shape([-0.5, 1, -0.5, 0.42, -0.42, 0.24, -0.24, 0.1, 0, 0, 0.24, 0.1, 0.42, 0.24, 0.5, 0.42, 0.5, 1], x, y - h, w, h, c, a)
}

func dome(_ g: Pen, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ c: RGB, _ a: Double) {
    g.shape([-0.46, 1, -0.5, 0.84, -0.49, 0.68, -0.43, 0.5, -0.33, 0.34, -0.2, 0.2, -0.08, 0.1, 0, 0, 0.08, 0.1, 0.2, 0.2, 0.33, 0.34, 0.43, 0.5, 0.49, 0.68, 0.5, 0.84, 0.46, 1], x, y - h, w, h, c, a)
}

func house(_ pen: Pen, _ px: Double, _ py: Double, _ w: Double, _ h: Double, _ i: Int, _ wall: RGB, _ shade: RGB, _ lit: Double) {
    let g = pen.at(px, py, 1.0)
    let x = 0.0
    let y = 0.0
    let tint = wrap(Double(i) * 0.37, 1.0) * 0.5
    let c = mix(wall, shade, tint)
    g.rect(x, y - h, w, h + 14.0, 3.0, c, 1.0)
    g.rect(x + w * 0.74, y - h + 3.0, w * 0.26, h + 10.0, 0.0, shade, 0.55)
    g.rect(x - 2.0, y - h - 3.0, w + 4.0, 6.0, 2.0, shade, 1.0)
    if wrap(Double(i), 4.0) == 1.0 {
        dome(g, x + w * 0.5, y - h - 2.0, w * 0.6, w * 0.42, wall, 1.0)
    }
    let glass = mix(rgb(0x1B434D), rgb(0xFFD677), lit)
    arch(g, x + w * 0.26, y - h * 0.52, 9.0, 13.0, glass, 0.95)
    arch(g, x + w * 0.56, y - h * 0.52, 9.0, 13.0, glass, 0.95)
    arch(g, x + w * 0.42, y + 2.0, 12.0, 18.0, rgb(0x08262F), 0.55)
}

func minaret(_ pen: Pen, _ px: Double, _ py: Double, _ h: Double, _ wall: RGB, _ shade: RGB, _ lit: Double) {
    let g = pen.at(px, py, 1.0)
    let x = 0.0
    let y = 0.0
    g.rect(x - 6.5, y - h * 0.58, 13.0, h * 0.58, 1.0, wall, 1.0)
    g.rect(x + 2.0, y - h * 0.58, 4.5, h * 0.58, 0.0, shade, 0.7)
    g.rect(x - 9.5, y - h * 0.60, 19.0, 5.0, 2.0, shade, 1.0)
    g.rect(x - 4.8, y - h * 0.84, 9.6, h * 0.25, 1.0, wall, 1.0)
    g.rect(x + 1.2, y - h * 0.84, 3.6, h * 0.25, 0.0, shade, 0.7)
    g.rect(x - 7.5, y - h * 0.86, 15.0, 4.5, 2.0, shade, 1.0)
    dome(g, x, y - h * 0.86, 10.0, 13.0, rgb(0xC9A24B), 1.0)
    g.rect(x - 0.9, y - h * 0.86 - 21.0, 1.8, 10.0, 0.9, rgb(0xC9A24B), 1.0)
    g.glow(x, y - h * 0.72, 18.0, rgb(0xFFD677), 0.55 * lit)
    arch(g, x, y - h * 0.66, 4.0, 9.0, mix(rgb(0x1B434D), rgb(0xFFE39A), lit), 1.0)
}

func mosque(_ pen: Pen, _ px: Double, _ py: Double, _ wall: RGB, _ shade: RGB, _ lit: Double) {
    let g = pen.at(px, py, 1.0)
    let x = 0.0
    let y = 0.0
    let white = mix(wall, rgb(0xFFFFFF), 0.38)
    minaret(g, x - 92.0, y, 158.0, white, shade, lit)
    minaret(g, x + 100.0, y, 176.0, white, shade, lit)
    dome(g, x + 48.0, y - 58.0, 34.0, 26.0, mix(rgb(0xB9C3BC), white, 0.4), 1.0)
    // The green dome.
    g.rect(x - 27.0, y - 76.0, 54.0, 20.0, 2.0, white, 1.0)
    dome(g, x, y - 72.0, 62.0, 52.0, rgb(0x1F7F72), 1.0)
    g.curve(x - 17.0, y - 80.0, x - 21.0, y - 98.0, x - 7.0, y - 112.0, 3.0, rgb(0x6CC296), 0.6)
    g.rect(x - 1.1, y - 140.0, 2.2, 18.0, 1.0, rgb(0xC9A24B), 1.0)
    g.oval(x, y - 128.0, 3.0, 3.0, rgb(0xC9A24B), 1.0)
    g.rect(x - 84.0, y - 60.0, 172.0, 74.0, 3.0, white, 1.0)
    g.rect(x - 87.0, y - 64.0, 178.0, 7.0, 2.0, shade, 1.0)
    g.rect(x - 84.0, y - 54.0, 172.0, 2.5, 0.0, rgb(0xC9A24B), 0.8)
    for i in 0..<7 {
        let ax: Double = x - 72.0 + Double(i) * 24.6
        g.glow(ax, y - 16.0, 20.0, rgb(0xFFD677), 0.35 * lit)
        arch(g, ax, y + 4.0, 16.0, 42.0, shade, 1.0)
        arch(g, ax, y + 4.0, 11.5, 36.0, mix(rgb(0x1F4F59), rgb(0xFFD98A), lit), 1.0)
    }
}

func palm(_ pen: Pen, _ px: Double, _ py: Double, _ s: Double, _ t: Double, _ leaf: RGB, _ trunk: RGB) {
    let g = pen.at(px, py, s)
    let x = 0.0
    let y = 0.0
    let sway = sin(t * 0.9) * 4.0
    let tx = x + 9.0 + sway
    let ty = y - 84.0
    g.curve(x, y, x - 3.0, y - 46.0, tx, ty, 6.5, trunk, 1.0)
    for i in 0..<8 {
        let a = Double(i) * 0.52 - 0.25
        let len: Double = (36.0 + 5.0 * sin(Double(i) * 2.0))
        let across = cos(a) * len
        let rise = sin(a) * len
        let ex: Double = tx + across + sway * 0.8
        let ey: Double = ty - rise * 0.62 + 13.0
        let mx = tx + across * 0.55
        let my: Double = ty - rise * 0.80 - 8.0
        g.curve(tx, ty, mx, my, ex, ey, 6.0, leaf, 1.0)
    }
}

/// The Games backdrop: a desert camp at night, with a fire and lanterns.
func drawCamp(_ pen: Pen, _ fullW: Double, _ fullH: Double, _ t: Double) {
    let u = min(fullW, 520.0) / 390.0
    let g = pen.at(0.0, 0.0, u)
    let W = fullW / u
    let H = fullH / u
    let y = H * 0.34
    g.sky(W, y + 60.0, rgb(0x080A24), rgb(0x1B2C5E), rgb(0x3E5F86))
    for i in 0..<60 {
        let n = Double(i)
        let nn = n * n
        let sx: Double = wrap(nn * 37.7 + n * 71.3, W)
        let sy: Double = wrap(n * 61.7 + nn * 5.3, y)
        let beat: Double = t * 1.4 + n * 1.9
        g.oval(sx, sy, 1.1, 1.1, rgb(0xFFF3C4), 0.45 + 0.4 * sin(beat))
    }
    // A shooting star now and then.
    let go = wrap(t * 0.16, 1.0)
    let trail: Double = max(0.0, sin(go * 9.4)) * (go < 0.33 ? 1.0 : 0.0)
    let mx: Double = W * 0.9 - go * W * 1.8
    let my: Double = y * 0.10 + go * y * 1.3
    g.curve(mx, my, mx + 26.0, my - 12.0, mx + 54.0, my - 25.0, 2.0, rgb(0xFFF3C4), trail)
    crescent(g, W * 0.84, y * 0.34, 20.0, rgb(0xFBE9B8), 1.0)
    ridge(g, W, y + 10.0, 40.0, 60.0, 0.012, rgb(0x263A66), 1.0)
    dune(g, W, H, y + 6.0, 90.0, rgb(0x3A3A62))
    let cx = W * 0.5
    let beat: Double = 0.85 + 0.15 * sin(t * 6.0)
    g.glow(cx, y + 50.0, 210.0, rgb(0xFFB347), 0.42 * beat)
    // Two tents with a string of lanterns between them.
    for k in 0..<2 {
        let s = k < 1 ? -1.0 : 1.0
        let a = g.at(cx + s * 142.0, y + 56.0, 1.0)
        a.shape([-92.0, 0.0, -76.0, -48.0, 0.0, -92.0, 76.0, -48.0, 92.0, 0.0], 0.0, 0.0, 1.0, 1.0, rgb(0x7A2C3C), 1.0)
        a.shape([-62.0, 0.0, -44.0, -62.0, 0.0, -92.0, 8.0, 0.0], 0.0, 0.0, 1.0, 1.0, rgb(0x9C3E4A), 1.0)
        a.shape([-20.0, 0.0, 0.0, -62.0, 20.0, 0.0], 0.0, 0.0, 1.0, 1.0, rgb(0xFFCF70), 0.9)
        a.curve(-76.0, -48.0, 0.0, -44.0, 76.0, -48.0, 3.0, rgb(0xE2B955), 1.0)
    }
    g.curve(cx - 142.0, y - 36.0, cx, y + 12.0, cx + 142.0, y - 36.0, 2.0, rgb(0xE2B955), 0.8)
    for i in 0..<5 {
        let n = Double(i) - 2.0
        let lx = cx + n * 44.0
        let ly: Double = y - 11.0 - n * n * 4.6
        let glowing: Double = 0.7 + 0.3 * sin(t * 3.0 + n)
        g.glow(lx, ly + 14.0, 32.0, rgb(0xFFCF70), 0.6 * glowing)
        g.shape([-7, 0, 7, 0, 5, 18, -5, 18], lx, ly + 4.0, 1.0, 1.0, rgb(0xE2B955), 1.0)
        g.shape([-4, 3, 4, 3, 3, 15, -3, 15], lx, ly + 4.0, 1.0, 1.0, rgb(0xFFF0BE), glowing)
    }
    dune(g, W, H, y + 52.0, 240.0, rgb(0x2A2C50))
    // The fire.
    for i in 0..<3 {
        let n = Double(i) - 1.0
        let lean: Double = sin(t * 5.0 + n * 2.0) * 4.0
        let tall: Double = 34.0 - abs(n) * 12.0 + sin(t * 7.0 + n) * 4.0
        g.shape([n * 13.0 - 11.0, y + 78.0, n * 13.0 + lean, y + 76.0 - tall, n * 13.0 + 11.0, y + 78.0], cx, 0.0, 1.0, 1.0, rgb(0xF08A2C), 0.95)
        g.shape([n * 13.0 - 5.0, y + 78.0, n * 13.0 + lean * 0.6, y + 77.0 - tall * 0.6, n * 13.0 + 5.0, y + 78.0], cx, 0.0, 1.0, 1.0, rgb(0xFFE08A), 1.0)
    }
    g.curve(cx - 26.0, y + 82.0, cx, y + 76.0, cx + 26.0, y + 84.0, 6.0, rgb(0x4A3020), 1.0)
    g.curve(cx - 26.0, y + 84.0, cx, y + 78.0, cx + 26.0, y + 80.0, 6.0, rgb(0x5E3E22), 1.0)
    dune(g, W, H, y + 110.0, 420.0, rgb(0x1B1F40))
    for i in 0..<18 {
        let n = Double(i)
        let up: Double = wrap(t * 0.22 + n * 0.27, 1.0)
        g.oval(cx + sin(n * 5.0 + t) * 24.0, y + 66.0 - up * 150.0, 1.6, 1.6, rgb(0xFFCF70), 1.0 - up)
    }
}

/// The Learn backdrop: a still pond in an Arabian oasis at night.
func drawOasis(_ pen: Pen, _ fullW: Double, _ fullH: Double, _ t: Double) {
    let u = min(fullW, 520.0) / 390.0
    let g = pen.at(0.0, 0.0, u)
    let W = fullW / u
    let H = fullH / u
    let shore = H * 0.36
    g.sky(W, shore + 30.0, rgb(0x03111C), rgb(0x0A3444), rgb(0x1E6A75))
    for i in 0..<40 {
        let n = Double(i)
        let nn = n * n
        let sx: Double = wrap(nn * 37.7 + n * 71.3, W)
        let sy: Double = wrap(n * 61.7 + nn * 5.3, shore * 0.8)
        let beat: Double = t * 1.4 + n * 1.9
        g.oval(sx, sy, 1.0, 1.0, rgb(0xFBE9B8), 0.45 + 0.4 * sin(beat))
    }
    let mx = W * 0.74
    g.glow(mx, shore * 0.36, 95.0, rgb(0xFBE9B8), 0.30)
    crescent(g, mx, shore * 0.36, 21.0, rgb(0xFBE9B8), 1.0)
    ridge(g, W, shore, 40.0, 74.0, 0.012, rgb(0x124754), 1.0)
    ridge(g, W, shore, 260.0, 40.0, 0.019, rgb(0x0E3B47), 1.0)
    for i in 0..<7 {
        let n = Double(i)
        let px: Double = wrap(n * 67.0 + 14.0, W + 40.0) - 10.0
        palm(g, px, shore + 14.0, 0.62 + wrap(n * 0.31, 0.34), t + n * 1.3, rgb(0x0B3A43), rgb(0x0F3640))
    }
    // The water.
    let deep = H - shore
    g.at(0.0, shore + 8.0, 1.0).sky(W, deep, rgb(0x1D6B76), rgb(0x0F4B59), rgb(0x07303D))
    g.glow(mx, shore + 70.0, 120.0, rgb(0xFBE9B8), 0.13)
    for i in 0..<9 {
        let n = Double(i)
        let y: Double = shore + 24.0 + n * 13.0
        let sway: Double = sin(t * 1.3 + n * 0.9) * 7.0
        let half = 24.0 - n * 1.6
        g.curve(mx - half + sway, y, mx + sway, y + 2.0, mx + half + sway, y, 2.0, rgb(0xFBE9B8), 0.34 - n * 0.03)
    }
    // Slow rings spreading on the surface.
    for i in 0..<7 {
        let n = Double(i)
        let life: Double = wrap(t * 0.11 + n * 0.37, 1.0)
        let rx = 12.0 + life * 74.0
        let cx = wrap(n * 141.0 + 50.0, W)
        let cy: Double = shore + 90.0 + wrap(n * 0.29, 0.86) * deep
        let fade = (1.0 - life) * 0.30
        var ring: [Double] = []
        for j in 0..<28 {
            let q = Double(j) * 0.2244
            ring.append(cos(q))
            ring.append(sin(q) * 0.24)
        }
        g.outline(ring, cx, cy, rx, rx, 1.3, rgb(0xBFE8E6), fade)
        g.outline(ring, cx, cy, rx * 0.6, rx * 0.6, 1.1, rgb(0xBFE8E6), fade * 0.8)
    }
    // Banks and reeds down both sides.
    var left: [Double] = [0.0, shore + 2.0]
    var right: [Double] = [W, shore + 2.0]
    for i in 0..<41 {
        let q = Double(i) / 40.0
        let y: Double = shore + 2.0 + q * deep
        let bend: Double = 15.0 * sin(q * 9.0) + 8.0 * sin(q * 21.0)
        left.append(24.0 + bend)
        left.append(y)
        let other: Double = 15.0 * sin(q * 8.0 + 2.0) + 7.0 * sin(q * 19.0)
        right.append(W - 22.0 + other)
        right.append(y)
    }
    left.append(0.0)
    left.append(H)
    right.append(W)
    right.append(H)
    g.shape(left, 0.0, 0.0, 1.0, 1.0, rgb(0x0B3742), 1.0)
    g.shape(right, 0.0, 0.0, 1.0, 1.0, rgb(0x0B3742), 1.0)
    for i in 0..<22 {
        let n = Double(i)
        let onLeft = wrap(n, 2.0) < 1.0
        let y: Double = shore + 60.0 + wrap(n * 0.173, 1.0) * (deep - 60.0)
        let x: Double = onLeft ? 6.0 + wrap(n * 7.0, 26.0) : W - 6.0 - wrap(n * 7.0, 26.0)
        let lean: Double = sin(t * 0.8 + n) * 4.0
        let tall = 26.0 + wrap(n * 11.0, 20.0)
        g.curve(x, y, x, y - tall * 0.6, x + lean, y - tall, 2.4, rgb(0x1A6468), 0.9)
        g.curve(x + 6.0, y, x + 7.0, y - tall * 0.5, x + 11.0 + lean, y - tall * 0.8, 2.0, rgb(0x15565C), 0.9)
    }
}

func drawSami(_ pen: Pen, _ px: Double, _ py: Double, _ s: Double, _ t: Double, _ happy: Bool) {
    let g = pen.at(px, py, s)
    let cx = 0.0
    let cy = 0.0
    let bob = sin(t * 2.2) * 3.0
    let wave = sin(t * 5.0) * 9.0
    let k = 0.98
    let x = cx - 40.0 * k
    let y = cy - 74.0 + bob
    let dark = rgb(0x4A3510)
    let ground = cy + 58.0
    // Floating diamond under his feet.
    g.glow(cx, cy + 73.0, 20.0, rgb(0xFFE296), 0.55 + 0.25 * sin(t * 2.0))
    g.shape([0, -8, 8, 0, 0, 8, -8, 0], cx, cy + 73.0, 1.0, 1.0, rgb(0xE2B955), 1.0)
    // Legs and Deep Green shoes.
    g.curve(cx - 13.0, y + 96.0 * k, cx - 15.0, y + 108.0 * k, cx - 13.0, ground, 5.0, dark, 1.0)
    g.curve(cx + 13.0, y + 96.0 * k, cx + 15.0, y + 108.0 * k, cx + 13.0, ground, 5.0, dark, 1.0)
    g.oval(cx - 17.0, ground + 2.0, 11.0, 6.0, rgb(0x145C41), 1.0)
    g.oval(cx + 17.0, ground + 2.0, 11.0, 6.0, rgb(0x145C41), 1.0)
    // Arms: one relaxed, one waving.
    g.curve(cx - 28.0, y + 62.0 * k, cx - 54.0, y + 70.0 * k, cx - 55.0, y + 88.0 * k, 5.0, dark, 1.0)
    g.oval(cx - 55.0, y + 90.0 * k, 6.5, 6.5, rgb(0xE2B955), 1.0)
    g.curve(cx + 27.0, y + 52.0 * k, cx + 54.0, y + 52.0 * k, cx + 57.0 + wave, y + 22.0 * k, 5.0, dark, 1.0)
    g.oval(cx + 57.0 + wave, y + 19.0 * k, 7.5, 7.5, rgb(0xE2B955), 1.0)
    // Fat, glossy gold body from the exact logo shape.
    g.outline(logoBody, x, y, k, k, 21.0, rgb(0x9A7426), 1.0)
    g.outline(logoBody, x - 1.0, y - 1.5, k, k, 16.0, rgb(0xDDB24C), 1.0)
    g.shape(logoBody, x, y, k, k, rgb(0xDDB24C), 1.0)
    g.outline(logoBody, x - 2.5, y - 4.0, k, k, 3.0, rgb(0xFBE7AE), 0.45)
    // Face.
    let ey = y + 26.0 * k
    // Sunglasses, never eyes.
    g.curve(cx - 34.0, ey - 5.0, cx, ey - 11.0, cx + 35.0, ey - 5.0, 5.0, rgb(0xF3D27C), 1.0)
    g.shape([-15, -10, 14, -10, 13, 5, 6, 13, -5, 13, -13, 6], cx - 16.0, ey, 1.12, 1.12, rgb(0xF3D27C), 1.0)
    g.shape([-14, -10, 15, -10, 13, 6, 5, 13, -6, 13, -13, 5], cx + 18.0, ey, 1.12, 1.12, rgb(0xF3D27C), 1.0)
    g.shape([-15, -10, 14, -10, 13, 5, 6, 13, -5, 13, -13, 6], cx - 16.0, ey, 0.93, 0.93, rgb(0x08222C), 1.0)
    g.shape([-14, -10, 15, -10, 13, 6, 5, 13, -6, 13, -13, 5], cx + 18.0, ey, 0.93, 0.93, rgb(0x08222C), 1.0)
    let shine: Double = 0.35 + 0.35 * max(0.0, sin(t * 1.3))
    g.shape([-9, -8, -3, -8, -8, 6, -12, 3], cx - 16.0, ey, 0.9, 0.9, rgb(0x9FE0E8), shine)
    g.shape([-9, -8, -3, -8, -8, 6, -12, 3], cx + 18.0, ey, 0.9, 0.9, rgb(0x9FE0E8), shine)
    g.oval(cx - 22.0, ey + 21.0, 6.0, 4.0, rgb(0xEE9A7A), 0.75)
    g.oval(cx + 28.0, ey + 18.0, 6.0, 4.0, rgb(0xEE9A7A), 0.75)
    if happy {
        g.shape([-11, 0, 11, 0, 9, 7, 4, 11, 0, 12, -4, 11, -9, 7], cx, ey + 19.0, 1.0, 1.0, rgb(0x6B2418), 1.0)
        g.oval(cx, ey + 28.0, 5.0, 2.6, rgb(0xE8745C), 1.0)
    } else {
        g.curve(cx - 8.0, ey + 24.0, cx, ey + 28.0, cx + 8.0, ey + 24.0, 3.4, rgb(0x6B2418), 1.0)
    }
}
