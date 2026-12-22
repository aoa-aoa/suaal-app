import Foundation

// One animated scene for each token. Only places, objects and nature: never a
// prophet, a Companion or any other person, and no faces.
//
// Every scene gets its size (W, H), the time t, and p, which runs from 0 to 1
// as the scene builds itself up when a token is won.

// ART

func stars(_ g: Pen, _ W: Double, _ h: Double, _ t: Double, _ a: Double) {
    for i in 0..<54 {
        let n = Double(i)
        let nn = n * n
        let x: Double = wrap(nn * 37.7 + n * 71.3, W)
        let y: Double = wrap(n * 61.7 + nn * 5.3, h)
        let beat: Double = t * 1.5 + n * 1.9
        let r = 0.8 + wrap(n, 3.0) * 0.5
        g.oval(x, y, r, r, rgb(0xFBE9B8), a * (0.55 + 0.4 * sin(beat)))
    }
}

func waves(_ g: Pen, _ W: Double, _ H: Double, _ y: Double, _ amp: Double, _ t: Double, _ c: RGB, _ a: Double) {
    var p: [Double] = [-20.0, H + 10.0]
    for i in 0..<49 {
        let x = W * Double(i) / 48.0
        let one: Double = sin(x * 0.022 + t) * amp
        let two: Double = sin(x * 0.051 - t * 1.4) * amp * 0.35
        p.append(x)
        p.append(y + one + two)
    }
    p.append(W + 20.0)
    p.append(H + 10.0)
    g.shape(p, 0.0, 0.0, 1.0, 1.0, c, a)
}

func rays(_ g: Pen, _ x: Double, _ y: Double, _ r: Double, _ t: Double, _ c: RGB, _ a: Double) {
    for i in 0..<14 {
        let q: Double = Double(i) * 0.4488 + t * 0.12
        let q2 = q + 0.16
        let beat: Double = 0.75 + 0.25 * sin(t * 1.7 + Double(i) * 2.1)
        let far = r * beat
        g.shape([x, y, x + cos(q) * far, y + sin(q) * far, x + cos(q2) * far, y + sin(q2) * far], 0.0, 0.0, 1.0, 1.0, c, a)
    }
}

func flame(_ pen: Pen, _ px: Double, _ py: Double, _ s: Double, _ t: Double, _ outer: RGB, _ inner: RGB, _ a: Double) {
    let g = pen.at(px, py, s)
    let lean = sin(t * 5.0) * 6.0
    let tall = 6.0 * sin(t * 7.3)
    g.glow(0.0, -26.0, 74.0, outer, a * 0.45)
    g.shape([0.0, -72.0 - tall, 16.0, -40.0, 27.0, -16.0, 20.0, 0.0, 0.0, 5.0, -20.0, 0.0, -27.0, -16.0, -14.0, -42.0], lean * 0.4, 0.0, 1.0, 1.0, outer, a)
    g.shape([0.0, -46.0 - tall, 10.0, -24.0, 15.0, -9.0, 9.0, 1.0, 0.0, 3.0, -9.0, 1.0, -15.0, -9.0, -9.0, -26.0], lean * 0.2, 0.0, 1.0, 1.0, inner, a)
}

func peak(_ g: Pen, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ c: RGB, _ side: RGB) {
    g.shape([-0.5, 0, -0.36, -0.42, -0.26, -0.55, -0.12, -0.9, 0, -1, 0.1, -0.86, 0.2, -0.6, 0.34, -0.4, 0.5, 0], x, y, w, h, c, 1.0)
    g.shape([0, -1, 0.1, -0.86, 0.2, -0.6, 0.34, -0.4, 0.5, 0, 0.12, 0, 0.05, -0.45], x, y, w, h, side, 0.8)
}

func banner(_ pen: Pen, _ px: Double, _ py: Double, _ s: Double, _ t: Double, _ c: RGB) {
    let g = pen.at(px, py, s)
    g.rect(-2.5, -150.0, 5.0, 150.0, 2.0, rgb(0x6A4A2A), 1.0)
    g.oval(0.0, -152.0, 5.5, 5.5, rgb(0xE2B955), 1.0)
    var p: [Double] = []
    for i in 0..<13 {
        let x = Double(i) * 7.5
        let lift: Double = sin(t * 4.0 - Double(i) * 0.55) * Double(i) * 0.75
        p.append(2.0 + x)
        p.append(-144.0 + lift)
    }
    for i in 0..<13 {
        let j = 12.0 - Double(i)
        let lift: Double = sin(t * 4.0 - j * 0.55) * j * 0.75
        p.append(2.0 + j * 7.5)
        p.append(-86.0 + lift)
    }
    g.shape(p, 0.0, 0.0, 1.0, 1.0, c, 1.0)
    g.outline(p, 0.0, 0.0, 1.0, 1.0, 2.0, rgb(0xE2B955), 0.9)
}

func openBook(_ pen: Pen, _ px: Double, _ py: Double, _ s: Double, _ t: Double) {
    let g = pen.at(px, py, s)
    g.shape([-6, 70, 6, 70, 58, 14, 48, 8, 0, 56, -48, 8, -58, 14], 0.0, 0.0, 1.0, 1.0, rgb(0x7A5230), 1.0)
    g.shape([-6, 70, 6, 70, -52, 118, -62, 112], 0.0, -36.0, 1.0, 1.0, rgb(0x5E3E22), 1.0)
    g.shape([-6, 70, 6, 70, 62, 112, 52, 118], 0.0, -36.0, 1.0, 1.0, rgb(0x6B4828), 1.0)
    g.shape([0, 6, -30, -8, -84, -14, -84, 34, -30, 40, 0, 52], 0.0, 0.0, 1.0, 1.0, rgb(0x1D6B66), 1.0)
    g.shape([0, 6, 30, -8, 84, -14, 84, 34, 30, 40, 0, 52], 0.0, 0.0, 1.0, 1.0, rgb(0x175A56), 1.0)
    g.shape([0, 2, -30, -13, -78, -19, -78, 27, -30, 33, 0, 46], 0.0, 0.0, 1.0, 1.0, rgb(0xFFF6DD), 1.0)
    g.shape([0, 2, 30, -13, 78, -19, 78, 27, 30, 33, 0, 46], 0.0, 0.0, 1.0, 1.0, rgb(0xF6E9C6), 1.0)
    for i in 0..<4 {
        let y = -5.0 + Double(i) * 9.0
        g.curve(-68.0, y - 3.0, -40.0, y - 2.0, -12.0, y + 7.0, 2.0, rgb(0xB08B3E), 0.6)
        g.curve(68.0, y - 3.0, 40.0, y - 2.0, 12.0, y + 7.0, 2.0, rgb(0xB08B3E), 0.6)
    }
}

func lantern(_ pen: Pen, _ px: Double, _ py: Double, _ s: Double, _ t: Double) {
    let g = pen.at(px + sin(t * 1.1 + px) * 3.0, py, s)
    let beat: Double = 0.75 + 0.25 * sin(t * 3.0 + px)
    g.glow(0.0, 26.0, 62.0, rgb(0xFFCF70), 0.55 * beat)
    g.curve(0.0, -30.0, 0.0, -15.0, 0.0, 0.0, 2.0, rgb(0xE2B955), 0.9)
    g.shape([-10, 8, 0, -4, 10, 8], 0.0, 0.0, 1.0, 1.0, rgb(0xE2B955), 1.0)
    g.shape([-14, 10, 14, 10, 10, 42, -10, 42], 0.0, 0.0, 1.0, 1.0, rgb(0xC9A24B), 1.0)
    g.shape([-10, 13, 10, 13, 7, 39, -7, 39], 0.0, 0.0, 1.0, 1.0, rgb(0xFFE7A3), beat)
    g.rect(-1.2, 12.0, 2.4, 28.0, 0.0, rgb(0xC9A24B), 1.0)
    g.rect(-11.0, 42.0, 22.0, 5.0, 2.0, rgb(0xE2B955), 1.0)
}

func nightSky(_ g: Pen, _ W: Double, _ H: Double, _ t: Double) {
    g.sky(W, H, rgb(0x03111C), rgb(0x0A3444), rgb(0x1E6A75))
    stars(g, W, H * 0.6, t, 1.0)
}

func scene_adam(_ g: Pen, _ W: Double, _ H: Double, _ t: Double, _ p: Double) {
    let y = H * 0.66
    g.sky(W, H, rgb(0x0A3A44), rgb(0x3C9A8C), rgb(0xF6E3A8))
    rays(g, W * 0.5, y - 150.0, H * 0.8, t, rgb(0xFFF3C4), 0.13)
    ridge(g, W, y, 30.0, 70.0, 0.012, rgb(0x2E8C74), 1.0)
    waves(g, W, H, y + 4.0, 3.0, t, rgb(0x5CC6C0), 1.0)
    ridge(g, W, H * 0.80, 150.0, 40.0, 0.013, rgb(0x1F6E50), 1.0)
    g.rect(0.0, H * 0.82, W, H * 0.2, 0.0, rgb(0x1F6E50), 1.0)
    let x = W * 0.5
    let grow = 0.25 + 0.75 * p
    let tree = g.at(x, H * 0.80, grow * 1.25)
    tree.curve(0.0, 0.0, -8.0, -60.0, 2.0, -118.0, 22.0, rgb(0x6E4A2A), 1.0)
    tree.curve(0.0, -70.0, 28.0, -92.0, 44.0, -122.0, 10.0, rgb(0x6E4A2A), 1.0)
    tree.curve(-2.0, -78.0, -30.0, -96.0, -46.0, -120.0, 10.0, rgb(0x6E4A2A), 1.0)
    for i in 0..<9 {
        let q = Double(i) * 0.698
        let bx: Double = cos(q) * 48.0 + sin(t + q) * 2.0
        let by = -140.0 + sin(q) * 30.0
        tree.oval(bx, by, 34.0, 28.0, mix(rgb(0x2F9A62), rgb(0x1E7A4F), wrap(Double(i) * 0.37, 1.0)), 1.0)
    }
    tree.oval(0.0, -150.0, 46.0, 36.0, rgb(0x46B878), 1.0)
    for i in 0..<8 {
        let q = Double(i) * 0.785 + 0.3
        tree.oval(cos(q) * 46.0, -138.0 + sin(q) * 28.0, 5.5, 5.5, rgb(0xF2C14E), p)
    }
    for i in 0..<12 {
        let n = Double(i)
        let fall: Double = wrap(t * 0.10 + n * 0.29, 1.0)
        let lx: Double = x - 90.0 + wrap(n * 47.0, 180.0) + sin(t + n) * 14.0
        g.oval(lx, H * 0.42 + fall * H * 0.38, 3.4, 2.0, rgb(0xBFF0B4), 1.0 - fall)
    }
}

func scene_nuh(_ g: Pen, _ W: Double, _ H: Double, _ t: Double, _ p: Double) {
    let y = H * 0.60
    g.sky(W, H, rgb(0x061019), rgb(0x173A4C), rgb(0x3E7484))
    g.glow(W * 0.72, H * 0.22, 130.0, rgb(0xCFE8EC), 0.35)
    for i in 0..<6 {
        let n = Double(i)
        let cx: Double = wrap(n * 97.0 + t * 14.0, W + 200.0) - 100.0
        g.oval(cx, H * (0.05 + 0.025 * wrap(n * 3.0, 5.0)), 90.0, 26.0, rgb(0x0E2632), 0.85)
    }
    waves(g, W, H, y - 14.0, 14.0, t * 0.9, rgb(0x2C6577), 1.0)
    let x: Double = W * 0.5 + sin(t * 0.7) * 6.0
    let rise = (1.0 - p) * 170.0
    let bob = sin(t * 1.3) * 9.0
    let tilt = sin(t * 1.1) * 7.0
    let a = g.at(x, y + bob + rise, 1.18)
    // The Ark.
    a.shape([-118.0, -40.0 - tilt, 118.0, -40.0 + tilt, 96.0, 24.0 + tilt * 0.6, 60.0, 40.0, -60.0, 40.0, -96.0, 24.0 - tilt * 0.6], 0.0, 0.0, 1.0, 1.0, rgb(0x7A4E2B), 1.0)
    for i in 0..<4 {
        let q = Double(i) * 15.0 - 24.0
        a.curve(-106.0 + Double(i) * 5.0, q - tilt * 0.8, 0.0, q + 9.0, 106.0 - Double(i) * 5.0, q + tilt * 0.8, 2.0, rgb(0x55341B), 0.8)
    }
    a.shape([-124.0, -46.0 - tilt, 124.0, -46.0 + tilt, 120.0, -36.0 + tilt, -120.0, -36.0 - tilt], 0.0, 0.0, 1.0, 1.0, rgb(0xA06B3C), 1.0)
    a.shape([-66.0, -44.0 - tilt * 0.5, 66.0, -44.0 + tilt * 0.5, 66.0, -84.0 + tilt * 0.5, -66.0, -84.0 - tilt * 0.5], 0.0, 0.0, 1.0, 1.0, rgb(0x8C5C34), 1.0)
    a.shape([-80.0, -82.0 - tilt * 0.6, 0.0, -116.0, 80.0, -82.0 + tilt * 0.6], 0.0, 0.0, 1.0, 1.0, rgb(0x5E3B20), 1.0)
    for i in 0..<4 {
        let wx = -44.0 + Double(i) * 29.0
        a.glow(wx, -64.0, 20.0, rgb(0xFFCF70), 0.6)
        arch(a, wx, -54.0, 13.0, 20.0, rgb(0xFFDD8C), 1.0)
    }
    waves(g, W, H, y + 24.0, 16.0, t * 1.2 + 2.0, rgb(0x1D5063), 0.96)
    waves(g, W, H, y + 74.0, 18.0, 5.0 - t * 1.4, rgb(0x133E50), 0.97)
    waves(g, W, H, y + 140.0, 20.0, t * 1.6 + 4.0, rgb(0x0B2C3B), 0.98)
    for i in 0..<16 {
        let n = Double(i)
        let fx: Double = wrap(n * 61.0 + t * 24.0, W)
        let fy: Double = y + 30.0 + wrap(n * 37.0, H * 0.3)
        g.curve(fx - 14.0, fy, fx, fy - 5.0, fx + 14.0, fy, 2.0, rgb(0xCDE9EC), 0.35)
    }
    for i in 0..<60 {
        let n = Double(i)
        let fall: Double = wrap(t * 1.7 + n * 0.173, 1.0)
        let rx = wrap(n * 53.0, W + 40.0)
        let ry = fall * H
        g.curve(rx, ry, rx - 3.0, ry + 9.0, rx - 6.0, ry + 18.0, 1.4, rgb(0xCFE8EC), 0.34)
    }
}

func scene_ibrahim(_ g: Pen, _ W: Double, _ H: Double, _ t: Double, _ p: Double) {
    let y = H * 0.74
    let cool = max(0.0, min(1.0, (p - 0.45) * 2.6))
    g.sky(W, H, mix(rgb(0x1A0B08), rgb(0x04202B), cool), mix(rgb(0x6A230F), rgb(0x0E5564), cool), mix(rgb(0xE07A2C), rgb(0x63BDB4), cool))
    ridge(g, W, y, 60.0, 70.0, 0.012, mix(rgb(0x3A140B), rgb(0x0C4450), cool), 1.0)
    g.rect(0.0, y, W, H, 0.0, mix(rgb(0x2A0F08), rgb(0x0C3A3C), cool), 1.0)
    let outer = mix(rgb(0xF08A2C), rgb(0x4CC9C0), cool)
    let inner = mix(rgb(0xFFE08A), rgb(0xE4FFFA), cool)
    for i in 0..<11 {
        let n = Double(i)
        let fx: Double = W * 0.5 - 150.0 + n * 30.0
        let mid: Double = 1.0 - abs(n - 5.0) / 7.0
        flame(g, fx, y + 14.0 + wrap(n * 7.0, 12.0), 0.8 + mid * 1.5, t + n * 0.8, outer, inner, 0.86)
    }
    // Where it has cooled, a garden grows.
    for i in 0..<14 {
        let n = Double(i)
        let fx: Double = W * 0.5 - 170.0 + n * 26.0
        let tall: Double = (18.0 + wrap(n * 11.0, 16.0)) * cool
        let sway: Double = sin(t * 1.4 + n) * 3.0
        g.curve(fx, y + 46.0, fx, y + 40.0 - tall * 0.5, fx + sway, y + 46.0 - tall, 2.6, rgb(0x2F9A62), cool)
        g.oval(fx + sway, y + 44.0 - tall, 5.0, 5.0, rgb(0xF2C14E), cool)
    }
    for i in 0..<26 {
        let n = Double(i)
        let up: Double = wrap(t * 0.24 + n * 0.21, 1.0)
        let sx: Double = W * 0.5 + sin(n * 3.1) * 130.0 + sin(t * 2.0 + n) * 8.0
        g.oval(sx, y - up * H * 0.55, 2.2, 2.2, inner, 1.0 - up)
    }
}

func scene_musa(_ g: Pen, _ W: Double, _ H: Double, _ t: Double, _ p: Double) {
    let y = H * 0.42
    g.sky(W, H, rgb(0x061A2C), rgb(0x1E6A83), rgb(0xF3CF8A))
    rays(g, W * 0.5, y, H * 0.7, t, rgb(0xFFE9B8), 0.16)
    g.glow(W * 0.5, y, 170.0, rgb(0xFFE9B8), 0.8)
    ridge(g, W, y + 10.0, 80.0, 34.0, 0.014, rgb(0x8A6A48), 1.0)
    // The dry path.
    g.shape([W * 0.5 - 12.0, y + 6.0, W * 0.5 + 12.0, y + 6.0, W * 0.5 + 150.0, H + 10.0, W * 0.5 - 150.0, H + 10.0], 0.0, 0.0, 1.0, 1.0, rgb(0xD9B476), 1.0)
    for i in 0..<9 {
        let q = Double(i) / 9.0
        let py: Double = y + 14.0 + q * q * (H - y)
        g.oval(W * 0.5 + sin(Double(i) * 2.3) * q * 70.0, py, 4.0 + q * 16.0, 1.5 + q * 5.0, rgb(0xB98F54), 0.7)
    }
    // Two walls of water, standing.
    let gap = p
    for k in 0..<4 {
        let n = Double(k)
        let shade = mix(rgb(0x3FA7BC), rgb(0x0B3F5A), n / 3.0)
        var l: [Double] = [-10.0, H + 10.0]
        var r: [Double] = [W + 10.0, H + 10.0]
        for i in 0..<21 {
            let q = Double(i) / 20.0
            let yy: Double = H + 10.0 - q * (H * (0.86 - n * 0.11))
            let open: Double = (14.0 + (1.0 - q) * 128.0 + n * 26.0) * gap
            let curl: Double = sin(q * 9.0 + t * 1.8 + n) * 6.0 + q * q * 26.0
            l.append(W * 0.5 - open + curl)
            l.append(yy)
            r.append(W * 0.5 + open - curl)
            r.append(yy)
        }
        l.append(-10.0)
        l.append(H * (0.12 + n * 0.10))
        r.append(W + 10.0)
        r.append(H * (0.12 + n * 0.10))
        g.shape(l, 0.0, 0.0, 1.0, 1.0, shade, 0.93)
        g.shape(r, 0.0, 0.0, 1.0, 1.0, shade, 0.93)
    }
    for i in 0..<26 {
        let n = Double(i)
        let fall: Double = wrap(t * 0.5 + n * 0.31, 1.0)
        let side = wrap(n, 2.0) < 1.0 ? -1.0 : 1.0
        let edge: Double = W * 0.5 + side * (66.0 + wrap(n * 23.0, 70.0))
        g.curve(edge, H * 0.2 + fall * H * 0.7, edge, H * 0.2 + fall * H * 0.7 + 14.0, edge, H * 0.2 + fall * H * 0.7 + 28.0, 2.0, rgb(0xDDF6FA), 0.35)
    }
    // The staff, planted in the sand.
    let s = g.at(W * 0.5, H * 0.80, 1.0)
    s.glow(0.0, -60.0, 80.0, rgb(0xFFE9B8), 0.5 * p)
    s.curve(0.0, 20.0, -4.0, -50.0, 2.0, -118.0, 8.0, rgb(0x5E3B20), 1.0)
    s.curve(2.0, -118.0, 8.0, -140.0, 24.0, -130.0, 8.0, rgb(0x5E3B20), 1.0)
}

func scene_isa(_ g: Pen, _ W: Double, _ H: Double, _ t: Double, _ p: Double) {
    let y = H * 0.70
    g.sky(W, H, rgb(0x0A1F3A), rgb(0x3B6E8C), rgb(0xF7D9A0))
    stars(g, W, H * 0.4, t, 0.9)
    g.glow(W * 0.5, H * 0.24, 120.0, rgb(0xFFF3C4), 0.6 * p)
    ridge(g, W, y, 0.0, 54.0, 0.011, rgb(0x7C6A55), 1.0)
    g.rect(0.0, y, W, H, 0.0, rgb(0xCFA56B), 1.0)
    // The stream.
    for i in 0..<4 {
        let n = Double(i)
        g.curve(W * 0.5 - 40.0 - n * 4.0, y + 36.0, W * 0.5 + 60.0, y + 80.0 + n * 12.0, -30.0, H - 10.0 + n * 6.0, 26.0 - n * 6.0, mix(rgb(0x2A7F95), rgb(0xBFEDEE), n / 3.0), p)
    }
    // The palm, heavy with dates.
    let a = g.at(W * 0.5 + 20.0, y + 40.0, 1.7)
    let sway = sin(t * 0.9) * 5.0
    a.curve(0.0, 0.0, -14.0, -70.0, 4.0 + sway, -138.0, 15.0, rgb(0x7A5230), 1.0)
    for i in 0..<9 {
        let q = Double(i) * 0.46 - 0.28
        let across = cos(q) * 70.0
        let up = sin(q) * 70.0
        a.curve(4.0 + sway, -138.0, 4.0 + across * 0.55, -150.0 - up * 0.8, 4.0 + across + sway, -118.0 - up * 0.5, 8.0, rgb(0x2F8C5C), 1.0)
    }
    for i in 0..<12 {
        let n = Double(i)
        let dx = -16.0 + wrap(n * 9.0, 40.0)
        a.oval(dx + sway, -126.0 + wrap(n * 7.0, 24.0), 4.6, 6.0, rgb(0xA2491E), p)
    }
    for i in 0..<6 {
        let n = Double(i)
        let fall: Double = wrap(t * 0.45 + n * 0.19, 1.0)
        a.oval(-26.0 + n * 12.0, -108.0 + fall * fall * 108.0, 4.4, 5.8, rgb(0xB5571F), p * (1.0 - fall * 0.4))
    }
}

func scene_revelation(_ g: Pen, _ W: Double, _ H: Double, _ t: Double, _ p: Double) {
    nightSky(g, W, H, t)
    let y = H * 0.86
    crescent(g, W * 0.2, H * 0.16, 20.0, rgb(0xFBE9B8), 1.0)
    ridge(g, W, y, 90.0, 110.0, 0.010, rgb(0x0F3F4B), 1.0)
    peak(g, W * 0.52, y, 420.0, H * 0.56, rgb(0x2E4A52), rgb(0x1E363E))
    let cx = W * 0.52
    let cy = H * 0.47
    let beam: Double = p * (0.85 + 0.15 * sin(t * 2.0))
    g.shape([cx - 24.0, cy + 6.0, cx + 24.0, cy + 6.0, cx + 90.0, -20.0, cx - 90.0, -20.0], 0.0, 0.0, 1.0, 1.0, rgb(0xFFE9B8), 0.16 * beam)
    g.shape([cx - 14.0, cy + 6.0, cx + 14.0, cy + 6.0, cx + 44.0, -20.0, cx - 44.0, -20.0], 0.0, 0.0, 1.0, 1.0, rgb(0xFFF6DD), 0.22 * beam)
    g.glow(cx, cy, 120.0, rgb(0xFFE296), 0.85 * beam)
    g.shape([-34, 24, -30, -6, -14, -24, 6, -27, 24, -14, 33, 8, 34, 24], cx, cy, 1.0, 1.0, rgb(0x071C24), 1.0)
    g.glow(cx, cy + 8.0, 40.0, rgb(0xFFE296), 1.0 * beam)
    for i in 0..<18 {
        let n = Double(i)
        let down: Double = wrap(t * 0.16 + n * 0.27, 1.0)
        g.oval(cx + sin(n * 5.0 + t * 0.6) * (60.0 - down * 44.0), down * cy, 2.2, 2.2, rgb(0xFFF3C4), beam * (0.4 + 0.6 * down))
    }
    dune(g, W, H, H * 0.88, 0.0, rgb(0x0B2C38))
}

func scene_hijrah(_ g: Pen, _ W: Double, _ H: Double, _ t: Double, _ p: Double) {
    nightSky(g, W, H, t)
    let y = H * 0.58
    g.glow(W * 0.62, y, 150.0, rgb(0xFFD98A), 0.55 * p)
    crescent(g, W * 0.24, H * 0.18, 24.0, rgb(0xFBE9B8), 1.0)
    let city = g.at(W * 0.62, y + 6.0, 0.55)
    mosqueless(city, t, p)
    ridge(g, W, y + 6.0, 200.0, 26.0, 0.014, rgb(0x0E3B47), 1.0)
    dune(g, W, H, y + 14.0, 40.0, rgb(0x1B5560))
    dune(g, W, H, y + 74.0, 260.0, rgb(0x12424E))
    dune(g, W, H, y + 150.0, 420.0, rgb(0x0B2F3A))
    // Footprints of two travellers crossing the sand, towards the lights.
    for i in 0..<18 {
        let q = Double(i) / 17.0
        let on = q < p ? 1.0 : 0.0
        let back = 1.0 - q
        let fx: Double = W * 0.62 - back * W * 0.42 + sin(q * 7.0) * 26.0
        let fy: Double = y + 26.0 + back * back * (H * 0.36)
        let s = 1.6 + back * 4.6
        g.oval(fx, fy, s, s * 0.5, rgb(0xFFE7A3), 0.75 * on)
        g.oval(fx + s * 3.4, fy + s, s, s * 0.5, rgb(0xFFE7A3), 0.75 * on)
    }
}

func mosqueless(_ g: Pen, _ t: Double, _ p: Double) {
    let wall = rgb(0x3E7480)
    let shade = rgb(0x2B5A66)
    for i in 0..<7 {
        let n = Double(i)
        house(g, -210.0 + n * 60.0, 0.0, 48.0 + wrap(n * 13.0, 14.0), 40.0 + wrap(n * 29.0, 36.0), i, wall, shade, p)
    }
    for i in 0..<5 {
        let n = Double(i)
        palm(g, -190.0 + n * 96.0, 8.0, 1.0, t + n, rgb(0x0F4650), rgb(0x174A54))
    }
}

func scene_badr(_ g: Pen, _ W: Double, _ H: Double, _ t: Double, _ p: Double) {
    let y = H * 0.68
    g.sky(W, H, rgb(0x1A1030), rgb(0x8E3B3A), rgb(0xF7C56B))
    rays(g, W * 0.5, y, H * 0.9, t, rgb(0xFFE9B8), 0.18 * p)
    g.oval(W * 0.5, y, 74.0, 74.0, rgb(0xFFE3A1), 1.0)
    ridge(g, W, y + 6.0, 0.0, 46.0, 0.013, rgb(0x6A2C2A), 1.0)
    dune(g, W, H, y + 12.0, 80.0, rgb(0x8A4A30))
    banner(g, W * 0.5, y + 46.0, 1.5 * (0.4 + 0.6 * p), t, rgb(0xF6F0E0))
    banner(g, W * 0.18, y + 66.0, 1.0 * p, t + 1.0, rgb(0x16505A))
    banner(g, W * 0.72, y + 70.0, 1.0 * p, t + 2.0, rgb(0x16505A))
    dune(g, W, H, y + 76.0, 300.0, rgb(0x57281F))
    for i in 0..<16 {
        let n = Double(i)
        let sx: Double = wrap(n * 71.0 + t * 26.0, W + 120.0) - 60.0
        g.oval(sx, y + 74.0 + sin(n * 2.0) * 12.0, 40.0, 10.0, rgb(0xF3CF9A), 0.10)
    }
    for i in 0..<12 {
        let n = Double(i)
        let down: Double = wrap(t * 0.14 + n * 0.23, 1.0)
        g.curve(W * (0.05 + 0.08 * n), down * y - 26.0, W * (0.05 + 0.08 * n), down * y - 12.0, W * (0.05 + 0.08 * n), down * y, 2.4, rgb(0xFFF6DD), 0.55 * p * (1.0 - down))
    }
}

func scene_trench(_ g: Pen, _ W: Double, _ H: Double, _ t: Double, _ p: Double) {
    let y = H * 0.56
    let z = min(1.0, H / 640.0)
    g.sky(W, H, rgb(0x060F1C), rgb(0x24425C), rgb(0x7D95A0))
    ridge(g, W, y, 140.0, 60.0, 0.012, rgb(0x2A4254), 1.0)
    // Tents of the armies, pulled about by the wind.
    for i in 0..<5 {
        let n = Double(i)
        let shake: Double = sin(t * 7.0 + n) * 5.0 * p
        let tx: Double = W * (0.12 + 0.19 * n) + p * 16.0
        g.shape([-28.0, 0.0, 0.0 + shake, -36.0, 28.0, 0.0], tx, y + 8.0, 1.0, 1.0, rgb(0x5C4A46), 1.0)
        g.curve(tx + shake, y - 28.0, tx + 14.0, y - 40.0 + shake, tx + 34.0, y - 32.0, 3.0, rgb(0x8E3B3A), 1.0)
    }
    g.rect(0.0, y + 6.0, W, H, 0.0, rgb(0x8B7354), 1.0)
    // The trench itself.
    let d = 0.2 + 0.8 * p
    let q1 = y + 62.0 * z
    let q2 = y + 48.0 * z
    let deep = 116.0 * d * z
    let edge = 40.0 * d * z
    g.shape([-10.0, q1, W + 10.0, q2, W + 10.0, q2 + deep, -10.0, q1 + deep], 0.0, 0.0, 1.0, 1.0, rgb(0x3A2C20), 1.0)
    g.shape([-10.0, q1, W + 10.0, q2, W + 10.0, q2 + edge, -10.0, q1 + edge], 0.0, 0.0, 1.0, 1.0, rgb(0x6B543B), 1.0)
    for i in 0..<12 {
        let n = Double(i)
        g.oval(n * 38.0 + 6.0, y + 190.0 * z + sin(n * 2.0) * 7.0, 26.0, 13.0, rgb(0x9C8261), 1.0)
    }
    g.rect(0.0, y + 194.0 * z, W, H, 0.0, rgb(0x9C8261), 1.0)
    // The pick that broke the rock.
    let a = g.at(W * 0.5, y + 200.0 * z, 0.5 + 0.85 * z)
    a.shape([-46, 20, -34, -10, -8, -24, 22, -18, 42, 4, 48, 20], 0.0, 0.0, 1.0, 1.0, rgb(0x6F7C80), 1.0)
    a.curve(-4.0, -22.0, 2.0, -6.0, -8.0, 18.0, 3.0 * p, rgb(0xFFE296), p)
    a.curve(0.0, -8.0, 14.0, 0.0, 22.0, 16.0, 2.0 * p, rgb(0xFFE296), p)
    a.curve(-2.0, -26.0, 24.0, -62.0, 44.0, -98.0, 8.0, rgb(0x6A4A2A), 1.0)
    a.curve(-30.0, -34.0, 0.0, -44.0, 16.0, -8.0, 8.0, rgb(0xC5D2D4), 1.0)
    // The wind.
    for i in 0..<16 {
        let n = Double(i)
        let wx: Double = wrap(n * 83.0 + t * 300.0, W + 260.0) - 130.0
        let wy: Double = H * 0.12 + wrap(n * 47.0, H * 0.62)
        g.curve(wx - 56.0, wy, wx, wy - 10.0 + sin(t + n) * 6.0, wx + 60.0, wy, 2.0, rgb(0xEAF6F6), 0.34 * p)
    }
}

func scene_abubakr(_ g: Pen, _ W: Double, _ H: Double, _ t: Double, _ p: Double) {
    // Looking out from inside the cave of Thawr as the light comes.
    let cx = W * 0.5
    let y = H * 0.60
    g.sky(W, H, mix(rgb(0x03111C), rgb(0x174A78), p), mix(rgb(0x072B39), rgb(0x6FA8B8), p), mix(rgb(0x0E3A46), rgb(0xFFD99A), p))
    stars(g, W, H * 0.5, t, 1.0 - p * 0.6)
    crescent(g, cx + 44.0, H * 0.30, 22.0, rgb(0xFBE9B8), 1.0)
    g.glow(cx - 40.0, y, 190.0, rgb(0xFFE3A1), 0.85 * p)
    ridge(g, W, y + 10.0, 60.0, 56.0, 0.015, mix(rgb(0x0C3642), rgb(0x7C6A62), p), 1.0)
    dune(g, W, H, y + 10.0, 130.0, mix(rgb(0x0A2C38), rgb(0xB98A5E), p))
    // The mouth of the cave.
    let r = W * 0.36
    let high = min(H * 0.34, W * 0.56)
    var rock: [Double] = [-10.0, -10.0, W + 10.0, -10.0, W + 10.0, H + 10.0, -10.0, H + 10.0, -10.0, H * 0.5]
    for i in 0..<33 {
        let q = 3.1416 - Double(i) * 0.19635
        let rough: Double = 1.0 + 0.05 * sin(Double(i) * 2.7) + 0.04 * sin(Double(i) * 5.1)
        rock.append(cx + cos(q) * r * rough)
        rock.append(H * 0.50 + sin(q) * high * rough)
    }
    rock.append(-10.0)
    rock.append(H * 0.5)
    g.shape(rock, 0.0, 0.0, 1.0, 1.0, mix(rgb(0x0A1A20), rgb(0x2C2A2C), p), 1.0)
    for i in 0..<14 {
        let q = Double(i) * 0.4488
        let ex: Double = cx + cos(q) * r * 1.22
        let ey: Double = H * 0.50 + sin(q) * high * 1.20
        g.oval(ex, ey, 30.0, 20.0, mix(rgb(0x10262E), rgb(0x4A4038), p), 0.7)
    }
    g.shape([cx - r * 0.7, H * 0.50 + high * 0.8, cx + r * 0.7, H * 0.50 + high * 0.8, cx + r * 1.3, H + 10.0, cx - r * 1.3, H + 10.0], 0.0, 0.0, 1.0, 1.0, rgb(0xFFE3A1), 0.16 * p)
    // A small fire inside.
    flame(g, cx, H * 0.50 + high * 1.18, 0.55, t, rgb(0xF08A2C), rgb(0xFFE08A), 1.0)
    for i in 0..<16 {
        let n = Double(i)
        let up: Double = wrap(t * 0.16 + n * 0.23, 1.0)
        g.oval(cx + sin(n * 4.0 + t) * 60.0, H * 0.50 + high * 1.1 - up * high * 1.6, 2.0, 2.0, rgb(0xFFE7A3), (1.0 - up) * 0.9)
    }
}

func well(_ g: Pen, _ x: Double, _ y: Double, _ s: Double) {
    let a = g.at(x, y, s)
    a.rect(-58.0, -46.0, 116.0, 62.0, 6.0, rgb(0x7F8F8E), 1.0)
    for i in 0..<9 {
        let n = Double(i)
        let row = floor(n / 3.0)
        a.rect(-54.0 + wrap(n, 3.0) * 37.0 + wrap(row, 2.0) * 6.0, -30.0 + row * 14.0, 32.0, 11.0, 3.0, rgb(0x95A6A4), 1.0)
    }
    a.oval(0.0, -46.0, 62.0, 17.0, rgb(0xA9B9B6), 1.0)
    a.oval(0.0, -46.0, 48.0, 12.0, rgb(0x0A2C38), 1.0)
}

func scene_umar(_ g: Pen, _ W: Double, _ H: Double, _ t: Double, _ p: Double) {
    let y = H * 0.76
    g.sky(W, H, rgb(0x082430), rgb(0x2C7E86), rgb(0xF3D59A))
    ridge(g, W, y, 40.0, 60.0, 0.012, rgb(0x2E6E70), 1.0)
    dune(g, W, H, y - 10.0, 90.0, rgb(0xBF9860))
    well(g, W * 0.5, y + 44.0, 1.45)
    g.rect(W * 0.5 - 98.0, y - 196.0, 10.0, 230.0, 3.0, rgb(0x6A4A2A), 1.0)
    g.rect(W * 0.5 + 88.0, y - 196.0, 10.0, 230.0, 3.0, rgb(0x6A4A2A), 1.0)
    g.rect(W * 0.5 - 106.0, y - 202.0, 212.0, 12.0, 4.0, rgb(0x7F5A34), 1.0)
    // The bucket grows as it rises, and overflows.
    let s = 0.7 + 1.1 * p
    let by: Double = y - 20.0 - p * 90.0 + sin(t * 1.5) * 3.0
    g.curve(W * 0.5, y - 192.0, W * 0.5, y - 150.0, W * 0.5, by - 26.0 * s, 4.0, rgb(0xE8D3A2), 1.0)
    let a = g.at(W * 0.5, by, s)
    a.glow(0.0, 0.0, 80.0, rgb(0xCFF6F6), 0.5 * p)
    a.curve(-24.0, -10.0, 0.0, -44.0, 24.0, -10.0, 3.0, rgb(0xC9A24B), 1.0)
    a.shape([-28, -12, 28, -12, 20, 34, -20, 34], 0.0, 0.0, 1.0, 1.0, rgb(0x8A5A30), 1.0)
    a.rect(-27.0, -4.0, 54.0, 5.0, 1.0, rgb(0xC9A24B), 1.0)
    a.rect(-23.0, 20.0, 46.0, 5.0, 1.0, rgb(0xC9A24B), 1.0)
    a.oval(0.0, -12.0, 28.0, 7.0, rgb(0x7FDDE4), 1.0)
    for i in 0..<14 {
        let n = Double(i)
        let fall: Double = wrap(t * 0.9 + n * 0.17, 1.0)
        let side = wrap(n, 2.0) < 1.0 ? -1.0 : 1.0
        a.oval(side * (28.0 + fall * 12.0), -10.0 + fall * fall * 84.0, 3.2, 5.0, rgb(0xBFF3F6), p * (1.0 - fall * 0.6))
    }
}

func scene_uthman(_ g: Pen, _ W: Double, _ H: Double, _ t: Double, _ p: Double) {
    g.sky(W, H, rgb(0x04202B), rgb(0x0F5560), rgb(0x1A7A78))
    let y = H * 0.58
    rays(g, W * 0.5, y - 20.0, H * 0.7, t, rgb(0xFFE9B8), 0.13 * p)
    arch(g, W * 0.5, H + 20.0, W * 1.04, H * 0.93, rgb(0x0B3D48), 0.8)
    lantern(g, W * 0.18, H * 0.20, 1.2, t)
    lantern(g, W * 0.82, H * 0.20, 1.2, t + 1.0)
    g.glow(W * 0.5, y, 190.0, rgb(0xFFE296), 0.65 * p)
    openBook(g, W * 0.5, y, 1.5, t)
    // Copies going out to every land.
    for i in 0..<6 {
        let n = Double(i)
        let q: Double = n * 1.047 + t * 0.20
        let far = 60.0 + 96.0 * p
        let c = g.at(W * 0.5 + cos(q) * far, y + 14.0 + sin(q) * far * 0.9, 0.34)
        openBook(c, 0.0, 0.0, 0.9 * p, t)
    }
    for i in 0..<16 {
        let n = Double(i)
        let up: Double = wrap(t * 0.2 + n * 0.23, 1.0)
        g.oval(W * 0.5 + sin(n * 4.0) * 90.0, y - up * 210.0, 2.2, 2.2, rgb(0xFFF3C4), p * (1.0 - up))
    }
}

func scene_ali(_ g: Pen, _ W: Double, _ H: Double, _ t: Double, _ p: Double) {
    let y = H * 0.72
    g.sky(W, H, rgb(0x0A1C38), rgb(0x3C6E92), rgb(0xF9D48E))
    rays(g, W * 0.76, H * 0.40, H * 0.6, t, rgb(0xFFF3C4), 0.16)
    g.oval(W * 0.76, H * 0.40, 32.0, 32.0, rgb(0xFFE9B8), 1.0)
    ridge(g, W, y, 60.0, 80.0, 0.012, rgb(0x5B7480), 1.0)
    // The fort at Khaybar.
    peak(g, W * 0.36, y + 20.0, 380.0, 170.0, rgb(0x8C7050), rgb(0x6A5238))
    let f = g.at(W * 0.36, y - 128.0, 1.0)
    f.rect(-74.0, -52.0, 148.0, 74.0, 0.0, rgb(0xB59468), 1.0)
    f.rect(-92.0, -84.0, 36.0, 106.0, 0.0, rgb(0xC4A477), 1.0)
    f.rect(56.0, -84.0, 36.0, 106.0, 0.0, rgb(0xA98A60), 1.0)
    for i in 0..<9 {
        f.rect(-92.0 + Double(i) * 21.0, i < 2 || i > 6 ? -94.0 : -62.0, 11.0, 12.0, 0.0, rgb(0xC4A477), 1.0)
    }
    arch(f, 0.0, 22.0, 34.0, 52.0, rgb(0x3A2C20), 1.0)
    dune(g, W, H, y + 22.0, 120.0, rgb(0xC79E65))
    dune(g, W, H, y + 92.0, 340.0, rgb(0x8E6C42))
    g.glow(W * 0.60, y - 60.0, 130.0, rgb(0xFFF3C4), 0.4 * p)
    banner(g, W * 0.60, y + 110.0, 1.75 * (0.3 + 0.7 * p), t, rgb(0xF8F3E4))
}

func scene_talhah(_ g: Pen, _ W: Double, _ H: Double, _ t: Double, _ p: Double) {
    let y = H * 0.78
    g.sky(W, H, rgb(0x1B0F16), rgb(0x7A3230), rgb(0xF0B263))
    peak(g, W * 0.5, y + 10.0, 560.0, H * 0.46, rgb(0x6B3029), rgb(0x4E211E))
    dune(g, W, H, y, 60.0, rgb(0x3E1B18))
    let a = g.at(W * 0.5, H * 0.52, 1.35)
    a.glow(0.0, 0.0, 150.0, rgb(0xFFE296), 0.7 * p)
    // Arrows that never got through.
    for i in 0..<7 {
        let n = Double(i)
        let come: Double = max(0.0, min(1.0, p * 2.2 - n * 0.16))
        let q = -2.6 + n * 0.36
        let far: Double = 84.0 + (1.0 - come) * 260.0
        let ax = cos(q) * far
        let ay = sin(q) * far
        let tx = cos(q) * (far + 78.0)
        let ty = sin(q) * (far + 78.0)
        a.curve(ax, ay, (ax + tx) * 0.5, (ay + ty) * 0.5, tx, ty, 3.4, rgb(0xE9D7B0), 1.0)
        a.oval(tx, ty, 5.0, 5.0, rgb(0x8E3B3A), 1.0)
    }
    a.oval(0.0, 0.0, 90.0, 90.0, rgb(0x7A5A20), 1.0)
    a.oval(-2.0, -3.0, 84.0, 84.0, rgb(0xD9AE4C), 1.0)
    a.oval(-2.0, -3.0, 70.0, 70.0, rgb(0x16505A), 1.0)
    for i in 0..<8 {
        let q = Double(i) * 0.785
        a.shape([0, -9, 7, 0, 0, 9, -7, 0], -2.0 + cos(q) * 54.0, -3.0 + sin(q) * 54.0, 1.0, 1.0, rgb(0xE8C873), 1.0)
    }
    a.oval(-2.0, -3.0, 34.0, 34.0, rgb(0xD9AE4C), 1.0)
    a.oval(-5.0, -7.0, 25.0, 25.0, rgb(0xF3D27C), 1.0)
    a.curve(-62.0, -36.0, -46.0, -66.0, -12.0, -76.0, 5.0, rgb(0xFFF3C4), 0.6)
}

func scene_zubayr(_ g: Pen, _ W: Double, _ H: Double, _ t: Double, _ p: Double) {
    let y = H * 0.74
    g.sky(W, H, rgb(0x0B1430), rgb(0x3E4F86), rgb(0xF2B98A))
    stars(g, W, H * 0.4, t, 0.7)
    ridge(g, W, y, 10.0, 70.0, 0.012, rgb(0x33406E), 1.0)
    // Dust of a rider going out and back.
    for i in 0..<16 {
        let n = Double(i)
        let sx: Double = wrap(t * 70.0 - n * 17.0, W + 200.0) - 60.0
        let grow = 6.0 + n * 2.0
        g.oval(sx, y + 12.0 - n * 0.8 + sin(n + t * 3.0) * 2.0, grow, grow * 0.7, rgb(0xE8C9A4), 0.40 * (1.0 - n / 16.0))
    }
    dune(g, W, H, y + 16.0, 100.0, rgb(0xA9764E))
    dune(g, W, H, y + 86.0, 260.0, rgb(0x6E4A3A))
    let a = g.at(W * 0.5, y + 110.0, 1.5)
    a.glow(0.0, -120.0, 120.0, rgb(0xFFE9B8), 0.5 * p)
    let drop = (1.0 - p) * -240.0
    a.curve(0.0, drop + 6.0, 0.0, drop - 80.0, 0.0, drop - 158.0, 6.0, rgb(0x7F5A34), 1.0)
    a.shape([0, -218, 13, -180, 6, -156, -6, -156, -13, -180], 0.0, drop, 1.0, 1.0, rgb(0xDCE7E8), 1.0)
    a.shape([0, -218, 13, -180, 6, -156, 0, -156], 0.0, drop, 1.0, 1.0, rgb(0xA9BBC0), 1.0)
    a.rect(-9.0, drop - 160.0, 18.0, 9.0, 2.0, rgb(0xE2B955), 1.0)
    let flap = sin(t * 4.0) * 5.0
    a.shape([2.0, -146.0, 40.0, -140.0 + flap, 66.0, -126.0 - flap, 38.0, -118.0 + flap, 2.0, -118.0], 0.0, drop, 1.0, 1.0, rgb(0xB4442F), 1.0)
    for i in 0..<3 {
        let r: Double = wrap(t * 0.5 + Double(i) * 0.33, 1.0)
        a.curve(-90.0 * r, 8.0, 0.0, 8.0 + 26.0 * r, 90.0 * r, 8.0, 2.0, rgb(0xFFE296), p * (1.0 - r))
    }
}

func scene_abdurrahman(_ g: Pen, _ W: Double, _ H: Double, _ t: Double, _ p: Double) {
    nightSky(g, W, H, t)
    let y = H * 0.76
    for i in 0..<3 {
        let n = Double(i)
        let sx: Double = W * (0.17 + 0.33 * n)
        let up: Double = max(0.0, min(1.0, p * 2.4 - n * 0.4))
        let a = g.at(sx, y + (1.0 - up) * 120.0, 0.95)
        a.rect(-58.0, -92.0, 6.0, 96.0, 1.0, rgb(0x6A4A2A), 1.0)
        a.rect(52.0, -92.0, 6.0, 96.0, 1.0, rgb(0x6A4A2A), 1.0)
        a.rect(-60.0, -34.0, 120.0, 40.0, 3.0, rgb(0x8A5A30), 1.0)
        for k in 0..<6 {
            let c: RGB = wrap(Double(k) + n, 2.0) < 1.0 ? rgb(0xF4EAD2) : (i == 1 ? rgb(0x8E2A35) : rgb(0x1D6B76))
            a.shape([-66.0 + Double(k) * 22.0, -88.0, -44.0 + Double(k) * 22.0, -88.0, -48.0 + Double(k) * 24.0 - 6.0, -124.0, -60.0 + Double(k) * 19.0 + 9.0, -124.0], 0.0, 0.0, 1.0, 1.0, c, 1.0)
            a.oval(-55.0 + Double(k) * 22.0, -88.0, 11.0, 8.0, c, 1.0)
        }
        for k in 0..<7 {
            let fruit: RGB = i == 0 ? rgb(0xD9782C) : (i == 1 ? rgb(0xF2C14E) : rgb(0x7C2F4A))
            a.oval(-48.0 + Double(k) * 16.0, -40.0 - wrap(Double(k), 2.0) * 7.0, 9.0, 9.0, fruit, 1.0)
        }
        lantern(a, 0.0, -84.0, 0.8, t + n)
    }
    g.rect(0.0, y + 4.0, W, H, 0.0, rgb(0x14414C), 1.0)
    // Scales, always balanced.
    let s = g.at(W * 0.5, H * 0.90, 1.0)
    let tip: Double = sin(t * 1.2) * 7.0 * (1.0 - 0.6 * p)
    s.glow(0.0, -50.0, 90.0, rgb(0xFFE296), 0.45 * p)
    s.rect(-3.0, -96.0, 6.0, 96.0, 2.0, rgb(0xE2B955), 1.0)
    s.curve(-64.0, -88.0 + tip, 0.0, -100.0, 64.0, -88.0 - tip, 5.0, rgb(0xE2B955), 1.0)
    s.shape([-86.0, -46.0 + tip, -42.0, -46.0 + tip, -54.0, -32.0 + tip, -74.0, -32.0 + tip], 0.0, 0.0, 1.0, 1.0, rgb(0xC9A24B), 1.0)
    s.shape([42.0, -46.0 - tip, 86.0, -46.0 - tip, 74.0, -32.0 - tip, 54.0, -32.0 - tip], 0.0, 0.0, 1.0, 1.0, rgb(0xC9A24B), 1.0)
    s.curve(-64.0, -88.0 + tip, -72.0, -66.0 + tip, -84.0, -46.0 + tip, 1.6, rgb(0xE2B955), 1.0)
    s.curve(-64.0, -88.0 + tip, -56.0, -66.0 + tip, -44.0, -46.0 + tip, 1.6, rgb(0xE2B955), 1.0)
    s.curve(64.0, -88.0 - tip, 72.0, -66.0 - tip, 84.0, -46.0 - tip, 1.6, rgb(0xE2B955), 1.0)
    s.curve(64.0, -88.0 - tip, 56.0, -66.0 - tip, 44.0, -46.0 - tip, 1.6, rgb(0xE2B955), 1.0)
}

func scene_sad(_ g: Pen, _ W: Double, _ H: Double, _ t: Double, _ p: Double) {
    nightSky(g, W, H, t)
    let y = H * 0.80
    ridge(g, W, y, 30.0, 100.0, 0.011, rgb(0x123F4C), 1.0)
    dune(g, W, H, y, 60.0, rgb(0x0B2C38))
    let a = g.at(W * 0.42, H * 0.56, 1.5)
    a.glow(0.0, 0.0, 120.0, rgb(0xFFE296), 0.35)
    let pull: Double = p < 0.55 ? p / 0.55 : max(0.0, 1.0 - (p - 0.55) * 9.0)
    a.curve(10.0, -104.0, 62.0 - pull * 8.0, 0.0, 10.0, 104.0, 9.0, rgb(0x8A5A30), 1.0)
    a.curve(12.0, -104.0, 58.0 - pull * 8.0, 0.0, 12.0, 104.0, 3.0, rgb(0xE2B955), 1.0)
    a.curve(10.0, -104.0, 10.0 - pull * 60.0, 0.0, 10.0, 104.0, 2.0, rgb(0xF4EAD2), 1.0)
    // The arrow leaves a trail of stars.
    let fly: Double = p < 0.55 ? 0.0 : min(1.0, (p - 0.55) / 0.45)
    let loop: Double = p >= 1.0 ? wrap(t * 0.35, 1.0) : fly
    let ax: Double = -30.0 * pull + loop * 190.0
    let ay = 0.0 - loop * 120.0
    let k = loop > 0.0 ? 1.0 : 0.0
    a.curve(ax - 20.0, ay + 10.0 * k, ax + 16.0, ay - 8.0 * k, ax + 56.0, ay - 30.0 * k, 4.0, rgb(0xF4EAD2), 1.0)
    a.shape([0, -7, 20, 0, 0, 7], ax + 52.0, ay - 28.0 * k, 1.0, 1.0, rgb(0xE2B955), 1.0)
    for i in 0..<16 {
        let n = Double(i)
        let back = n / 16.0
        let sx: Double = ax - 20.0 - back * 170.0 * loop
        let sy: Double = ay + 12.0 + back * 108.0 * loop
        a.oval(sx, sy + sin(n * 3.0 + t * 4.0) * 4.0, 3.4 * (1.0 - back), 3.4 * (1.0 - back), rgb(0xFFE7A3), k * (1.0 - back))
    }
}

func scene_said(_ g: Pen, _ W: Double, _ H: Double, _ t: Double, _ p: Double) {
    // A seed planted by the father, grown for the son.
    let y = H * 0.72
    g.sky(W, H, rgb(0x062430), rgb(0x2B8088), rgb(0xF6DFA2))
    rays(g, W * 0.5, H * 0.30, H * 0.7, t, rgb(0xFFF3C4), 0.13)
    g.oval(W * 0.5, H * 0.30, 34.0, 34.0, rgb(0xFFF0C2), 0.9)
    g.rect(0.0, y, W, H, 0.0, rgb(0x5A3E28), 1.0)
    dune(g, W, y + 30.0, y - 8.0, 60.0, rgb(0x2F7A58))
    let a = g.at(W * 0.5, y + 4.0, 1.5)
    for i in 0..<5 {
        let n = Double(i) - 2.0
        a.curve(0.0, 0.0, n * 14.0, 26.0, n * 34.0 * p, 44.0 + abs(n) * -6.0 + 26.0 * p, 5.0, rgb(0xC9A24B), 0.85 * p)
    }
    a.glow(0.0, 14.0, 46.0, rgb(0xFFE296), 0.7)
    a.oval(0.0, 10.0, 8.0, 11.0, rgb(0xF2C14E), 1.0)
    let tall = 120.0 * p
    a.curve(0.0, 0.0, -7.0, -tall * 0.5, 0.0, -tall, 8.0, rgb(0x2F7A48), 1.0)
    for i in 0..<8 {
        let n = Double(i)
        let at: Double = (0.22 + n * 0.105) * tall
        let side = wrap(n, 2.0) < 1.0 ? -1.0 : 1.0
        let open: Double = max(0.0, min(1.0, p * 2.4 - n * 0.16))
        let sway: Double = sin(t * 1.3 + n) * 3.0
        a.curve(0.0, -at, side * 18.0 * open, -at - 12.0 * open, side * 36.0 * open, -at - 5.0 + sway, 11.0 * open, rgb(0x46B06C), 1.0)
    }
    a.oval(0.0, -tall - 6.0, 15.0 * p, 15.0 * p, rgb(0xFFF6DD), 1.0)
    a.oval(0.0, -tall - 6.0, 7.0 * p, 7.0 * p, rgb(0xF2C14E), 1.0)
}

func scene_abuubaydah(_ g: Pen, _ W: Double, _ H: Double, _ t: Double, _ p: Double) {
    // The great ribs on the shore, high enough to ride under.
    let y = H * 0.66
    g.sky(W, H, rgb(0x0A2038), rgb(0x3F7C96), rgb(0xF8D49A))
    g.oval(W * 0.5, y - 26.0, 44.0, 44.0, rgb(0xFFE3A1), 1.0)
    g.glow(W * 0.5, y - 26.0, 160.0, rgb(0xFFE3A1), 0.5)
    waves(g, W, H, y, 5.0, t, rgb(0x2A7488), 1.0)
    for i in 0..<8 {
        let n = Double(i)
        g.curve(W * 0.5 - 40.0 + n * 3.0, y + 10.0 + n * 7.0, W * 0.5, y + 13.0 + n * 7.0, W * 0.5 + 40.0 - n * 3.0, y + 10.0 + n * 7.0, 2.4, rgb(0xFFE9B8), 0.5)
    }
    waves(g, W, H, y + 64.0, 7.0, 3.0 - t * 0.8, rgb(0xE9F6F2), 0.9)
    waves(g, W, H, y + 72.0, 7.0, 3.0 - t * 0.8, rgb(0xDDB67A), 1.0)
    for i in 0..<5 {
        let n = Double(i)
        let up: Double = max(0.0, min(1.0, p * 2.2 - n * 0.24))
        let s = 1.0 - n * 0.13
        let rx: Double = W * 0.5 + (n - 2.0) * 16.0
        let ry: Double = y + 170.0 - n * 22.0
        let high = 250.0 * s * up
        g.curve(rx - 96.0 * s, ry, rx - 120.0 * s, ry - high, rx, ry - high * 0.98, 15.0 * s, mix(rgb(0xFFF8E8), rgb(0xCDBD9C), n / 5.0), 1.0)
        g.curve(rx + 96.0 * s, ry, rx + 120.0 * s, ry - high, rx, ry - high * 0.98, 15.0 * s, mix(rgb(0xF1E5CB), rgb(0xB8A785), n / 5.0), 1.0)
    }
    dune(g, W, H, y + 164.0, 200.0, rgb(0xB98C52))
}

func scene_yunus(_ g: Pen, _ W: Double, _ H: Double, _ t: Double, _ p: Double) {
    g.sky(W, H, rgb(0x0E6478), rgb(0x08384E), rgb(0x020C18))
    let sea = H * 0.14
    g.at(0.0, 0.0, 1.0).sky(W, sea + 10.0, rgb(0x04101C), rgb(0x0A2838), rgb(0x1B5A6C))
    crescent(g, W * 0.72, sea * 0.5, 15.0, rgb(0xFBE9B8), 1.0)
    waves(g, W, H, sea, 6.0, t, rgb(0x0F6076), 1.0)
    waves(g, W, H, sea + 40.0, 9.0, 2.0 - t, rgb(0x0A4A60), 0.8)
    waves(g, W, H, H * 0.46, 12.0, t * 0.6, rgb(0x06303F), 0.75)
    for i in 0..<5 {
        let n = Double(i)
        let bx: Double = W * (0.44 + 0.09 * n) + sin(t * 0.5 + n) * 10.0
        g.shape([bx, sea, bx + 18.0, sea, bx - 40.0 - n * 12.0, H * 0.8, bx - 110.0 - n * 12.0, H * 0.8], 0.0, 0.0, 1.0, 1.0, rgb(0xBFEDEE), 0.07)
    }
    // The great fish, with a light inside it.
    let fx: Double = W * 0.5 + (1.0 - p) * -W + sin(t * 0.4) * 10.0
    let a = g.at(fx, H * 0.58 + sin(t * 0.8) * 9.0, 1.4)
    let tail = sin(t * 2.0) * 16.0
    a.shape([-84.0, 2.0, -122.0, -36.0 + tail, -146.0, -44.0 + tail, -132.0, 0.0 + tail * 0.8, -146.0, 40.0 + tail, -120.0, 32.0 + tail], 0.0, 0.0, 1.0, 1.0, rgb(0x2A6F8A), 1.0)
    a.shape([-98, 0, -70, -26, -30, -48, 20, -56, 66, -48, 100, -26, 116, 2, 108, 24, 78, 40, 30, 48, -26, 38, -70, 18], 0.0, 0.0, 1.0, 1.0, rgb(0x3A8BA6), 1.0)
    a.shape([108, 24, 78, 40, 30, 48, -26, 38, -70, 18, -20, 24, 40, 28, 84, 20], 0.0, 0.0, 1.0, 1.0, rgb(0xBFE2E6), 0.9)
    for i in 0..<5 {
        let n = Double(i)
        a.curve(30.0 + n * 14.0, 30.0 - n * 1.6, 34.0 + n * 14.0, 38.0 - n * 2.0, 38.0 + n * 13.0, 44.0 - n * 3.0, 1.6, rgb(0x3A8BA6), 0.7)
    }
    a.shape([0, 34, 26, 40, 10, 74 , -8, 66], 0.0, sin(t * 2.0) * 3.0, 1.0, 1.0, rgb(0x2A6F8A), 1.0)
    a.shape([6, -54, 30, -55, 14, -74, 2, -70], 0.0, 0.0, 1.0, 1.0, rgb(0x2A6F8A), 1.0)
    let glowBeat: Double = 0.7 + 0.3 * sin(t * 2.4)
    a.glow(-6.0, -4.0, 62.0, rgb(0xFFE296), 0.95 * glowBeat)
    a.oval(-6.0, -4.0, 6.0, 6.0, rgb(0xFFF6DD), glowBeat)
    for i in 0..<18 {
        let n = Double(i)
        let up: Double = wrap(t * 0.18 + n * 0.27, 1.0)
        let r = 2.0 + wrap(n, 4.0)
        g.oval(fx + 120.0 + sin(n * 2.0 + t) * 20.0 - n * 9.0, H * 0.58 - up * H * 0.42, r, r, rgb(0xCFF3F6), 0.5 * (1.0 - up))
    }
}

func scene_anas(_ g: Pen, _ W: Double, _ H: Double, _ t: Double, _ p: Double) {
    // Mount Uhud, and the scent of Paradise carried on the wind.
    let y = H * 0.74
    g.sky(W, H, rgb(0x14122E), rgb(0x7C4A72), rgb(0xFBC98A))
    rays(g, W * 0.5, H * 0.42, H * 0.7, t, rgb(0xFFE9D0), 0.17 * p)
    g.glow(W * 0.5, H * 0.42, 200.0, rgb(0xFFE3C0), 0.6 * p)
    peak(g, W * 0.14, y, 300.0, 170.0, rgb(0x6A3A46), rgb(0x51293A))
    peak(g, W * 0.86, y, 320.0, 190.0, rgb(0x6A3A46), rgb(0x51293A))
    peak(g, W * 0.5, y + 6.0, 460.0, 270.0, rgb(0x86474A), rgb(0x65333C))
    dune(g, W, H, y, 80.0, rgb(0x4A2430))
    for i in 0..<34 {
        let n = Double(i)
        let go: Double = wrap(t * 0.09 + n * 0.137, 1.0)
        let px: Double = -20.0 + go * (W + 40.0)
        let py: Double = H * 0.86 - go * H * 0.34 - wrap(n * 31.0, H * 0.34) + sin(t * 1.4 + n) * 14.0
        let turn = cos(t * 2.0 + n)
        g.shape([0, -7, 5, -1, 0, 8, -5, -1], px, py, turn, 1.0, mix(rgb(0xFFF1E4), rgb(0xF4A7A0), wrap(n * 0.37, 1.0)), 0.9 * p)
    }
}

func scene_bilal(_ g: Pen, _ W: Double, _ H: Double, _ t: Double, _ p: Double) {
    let y = H * 0.84
    g.sky(W, H, rgb(0x061524), rgb(0x2B6A80), rgb(0xF7C98C))
    stars(g, W, H * 0.4, t, 0.8)
    ridge(g, W, y, 20.0, 70.0, 0.012, rgb(0x2C5F6C), 1.0)
    let top = H * 0.36
    let x = W * 0.5
    // The call going out.
    for i in 0..<6 {
        let r: Double = wrap(t * 0.22 + Double(i) * 0.1667, 1.0)
        var ring: [Double] = []
        for j in 0..<36 {
            let q = Double(j) * 0.1745
            ring.append(cos(q))
            ring.append(sin(q))
        }
        g.outline(ring, x, top, r * W * 0.9, r * W * 0.9, 3.0, rgb(0xFFE296), 0.65 * p * (1.0 - r))
    }
    g.glow(x, top, 130.0, rgb(0xFFE296), 0.8 * p)
    let wall = rgb(0xE8D6B0)
    let shade = rgb(0xB99E72)
    minaret(g.at(x, y + 6.0, 1.9), 0.0, 0.0, 180.0, wall, shade, 1.0)
    let city = g.at(x, y + 12.0, 0.9)
    mosqueless(city, t, 1.0)
    dune(g, W, H, y + 6.0, 90.0, rgb(0x123F4C))
}

func scene_khadijah(_ g: Pen, _ W: Double, _ H: Double, _ t: Double, _ p: Double) {
    // A shell opening on a glowing pearl.
    g.sky(W, H, rgb(0x123A6A), rgb(0x3E78A8), rgb(0xBFD6E8))
    for i in 0..<5 {
        let n = Double(i)
        let bx: Double = W * (0.16 + 0.17 * n) + sin(t * 0.5 + n) * 12.0
        g.shape([bx, -10.0, bx + 26.0, -10.0, bx + 74.0, H * 0.86, bx - 20.0, H * 0.86], 0.0, 0.0, 1.0, 1.0, rgb(0xFFFFFF), 0.09)
    }
    let y = H * 0.70
    dune(g, W, H, y + 34.0, 60.0, rgb(0xE9D3B4))
    dune(g, W, H, y + 90.0, 240.0, rgb(0xD0B48E))
    let a = g.at(W * 0.5, y + 20.0, 1.35)
    a.oval(0.0, 34.0, 118.0, 16.0, rgb(0x8E7458), 0.35)
    let lift = p * 92.0
    // Upper shell, opening.
    var top: [Double] = []
    for i in 0..<25 {
        let q = 3.1416 + Double(i) * 0.1309
        let frill: Double = 1.0 + 0.045 * cos(Double(i) * 3.1416)
        top.append(cos(q) * 108.0 * frill)
        top.append(-4.0 + sin(q) * (26.0 + lift) * frill)
    }
    a.shape(top, 0.0, 0.0, 1.0, 1.0, rgb(0xF2C3C0), 1.0)
    for i in 0..<7 {
        let n = Double(i) - 3.0
        a.curve(0.0, -4.0, n * 17.0, -14.0 - lift * 0.5, n * 30.0, -4.0 - (24.0 + lift) * (1.0 - abs(n) * 0.13), 3.0, rgb(0xD99A9C), 0.9)
    }
    a.oval(0.0, -2.0, 96.0, 17.0, rgb(0xFFF0EA), 1.0)
    a.glow(0.0, -34.0, 150.0, rgb(0xFFFDF4), 0.95 * p)
    rays(a, 0.0, -34.0, 230.0, t, rgb(0xFFFDF4), 0.20 * p)
    a.oval(0.0, -30.0 * p - 4.0, 33.0, 33.0, rgb(0xEADFE8), p)
    a.oval(-2.0, -30.0 * p - 7.0, 30.0, 30.0, rgb(0xFFFBF6), p)
    a.oval(-12.0, -30.0 * p - 18.0, 9.0, 7.0, rgb(0xFFFFFF), p)
    a.curve(12.0, -30.0 * p + 16.0, 26.0, -30.0 * p + 6.0, 25.0, -30.0 * p - 10.0, 4.0, rgb(0xDCC8E6), 0.8 * p)
    // Lower shell.
    var low: [Double] = []
    for i in 0..<25 {
        let q = Double(i) * 0.1309
        let frill: Double = 1.0 + 0.045 * cos(Double(i) * 3.1416)
        low.append(cos(q) * 110.0 * frill)
        low.append(sin(q) * 46.0 * frill)
    }
    a.shape(low, 0.0, 0.0, 1.0, 1.0, rgb(0xE8AEB0), 1.0)
    for i in 0..<7 {
        let n = Double(i) - 3.0
        a.curve(n * 30.0, 3.0, n * 20.0, 24.0, n * 9.0, 43.0, 3.0, rgb(0xCB8488), 0.8)
    }
    for i in 0..<20 {
        let n = Double(i)
        let up: Double = wrap(t * 0.12 + n * 0.23, 1.0)
        let r = 2.5 + wrap(n * 1.7, 5.0)
        let px: Double = wrap(n * 59.0, W) + sin(t + n) * 8.0
        let py: Double = H * 0.95 - up * H
        g.oval(px, py, r, r, rgb(0xFFFFFF), 0.45 * (1.0 - up))
    }
}

func scene_yusuf(_ g: Pen, _ W: Double, _ H: Double, _ t: Double, _ p: Double) {
    // Eleven stars, the sun and the moon, above the well.
    let y = H * 0.80
    g.sky(W, H, rgb(0x080A2A), rgb(0x2B2F6E), rgb(0x7A5E96))
    stars(g, W, H * 0.7, t, 0.5)
    let cx = W * 0.5
    let cy = H * 0.36
    let bow = p * 26.0
    for i in 0..<11 {
        let q: Double = 3.40 + Double(i) * 0.284 + (1.0 - p) * 2.0
        let sx: Double = cx + cos(q) * W * 0.40
        let sy: Double = cy + sin(q) * W * 0.36 + bow
        let beat: Double = 0.8 + 0.2 * sin(t * 2.4 + Double(i))
        g.glow(sx, sy, 26.0, rgb(0xFFE9B8), 0.7 * beat)
        g.shape([0, -11, 3, -3, 11, 0, 3, 3, 0, 11, -3, 3, -11, 0, -3, -3], sx, sy, beat, beat, rgb(0xFFF3C4), 1.0)
    }
    g.glow(cx - 56.0, cy + bow, 96.0, rgb(0xFFD070), 0.7)
    g.oval(cx - 56.0, cy + bow, 31.0, 31.0, rgb(0xFFD878), 1.0)
    crescent(g, cx + 62.0, cy + bow, 29.0, rgb(0xF4F0DE), 1.0)
    ridge(g, W, y, 60.0, 54.0, 0.013, rgb(0x2A2656), 1.0)
    dune(g, W, H, y - 6.0, 40.0, rgb(0x3E3363))
    g.shape([cx - 40.0, y - 26.0, cx + 40.0, y - 26.0, cx + 92.0, cy + 60.0, cx - 92.0, cy + 60.0], 0.0, 0.0, 1.0, 1.0, rgb(0xFFE9B8), 0.10 * p)
    well(g, cx, y + 34.0, 1.25)
}

func scene_sulayman(_ g: Pen, _ W: Double, _ H: Double, _ t: Double, _ p: Double) {
    let y = H * 0.74
    g.sky(W, H, rgb(0x0A1A3C), rgb(0x2F6E9A), rgb(0xFCE0A0))
    rays(g, W * 0.5, y - 90.0, H * 0.7, t, rgb(0xFFF3C4), 0.14)
    ridge(g, W, y, 100.0, 60.0, 0.011, rgb(0x4C7E8E), 1.0)
    let a = g.at(W * 0.5, y + 10.0, 1.15 * (0.6 + 0.4 * p))
    let wall = rgb(0xF1DFB6)
    let shade = rgb(0xC9A874)
    for i in 0..<5 {
        let n = Double(i) - 2.0
        let tall = 190.0 - abs(n) * 46.0
        a.rect(n * 52.0 - 22.0, -tall, 44.0, tall, 2.0, wrap(Double(i), 2.0) < 1.0 ? wall : shade, 1.0)
        dome(a, n * 52.0, -tall + 2.0, 50.0, 44.0, rgb(0xD9AE4C), 1.0)
        arch(a, n * 52.0, -tall * 0.45, 16.0, 34.0, rgb(0xFFF0BE), 1.0)
    }
    arch(a, 0.0, 0.0, 34.0, 60.0, rgb(0x14606A), 1.0)
    // The floor of glass.
    g.rect(0.0, y + 10.0, W, H, 0.0, rgb(0x7FC3CC), 1.0)
    for i in 0..<9 {
        let n = Double(i)
        g.curve(W * 0.5 + (n - 4.0) * 16.0, y + 10.0, W * 0.5 + (n - 4.0) * 40.0, y + 70.0, W * 0.5 + (n - 4.0) * 90.0, H + 10.0, 1.6, rgb(0xE9FBFA), 0.6)
    }
    g.oval(W * 0.5, y + 60.0, 110.0, 30.0, rgb(0xFFF3C4), 0.35)
    // Birds wheeling overhead.
    for i in 0..<16 {
        let n = Double(i)
        let q: Double = t * 0.5 + n * 0.393
        let rr = 120.0 + wrap(n * 23.0, 60.0)
        let bx: Double = W * 0.5 + cos(q) * rr
        let by: Double = H * 0.24 + sin(q) * rr * 0.34
        let f: Double = sin(t * 8.0 + n) * 6.0
        g.curve(bx - 12.0, by - f, bx - 4.0, by - 4.0, bx, by, 2.6, rgb(0x0B2440), 0.9 * p)
        g.curve(bx, by, bx + 4.0, by - 4.0, bx + 12.0, by - f, 2.6, rgb(0x0B2440), 0.9 * p)
    }
}

func scene_aisha(_ g: Pen, _ W: Double, _ H: Double, _ t: Double, _ p: Double) {
    // Knowledge lit from one small lamp.
    g.sky(W, H, rgb(0x061C28), rgb(0x0E4450), rgb(0x17616A))
    arch(g, W * 0.5, H * 0.72, W * 0.94, H * 0.66, rgb(0x0A3340), 1.0)
    let y = H * 0.72
    for i in 0..<3 {
        let row = Double(i)
        let sy: Double = y - 118.0 - row * 74.0
        g.rect(W * 0.16, sy, W * 0.68, 7.0, 2.0, rgb(0x7A5230), 1.0)
        for k in 0..<9 {
            let n = Double(k)
            let tall: Double = 38.0 + wrap(n * 17.0 + row * 7.0, 18.0)
            let hue: Double = wrap(n * 0.37 + row * 0.3, 1.0)
            let on: Double = max(0.25, min(1.0, p * 3.0 - row * 0.7 - n * 0.08))
            g.rect(W * 0.19 + n * W * 0.070, sy - tall, W * 0.054, tall, 2.0, mix(rgb(0x8E2A35), rgb(0x1D6B76), hue), on)
            g.rect(W * 0.19 + n * W * 0.070, sy - tall + 8.0, W * 0.054, 3.0, 0.0, rgb(0xE2B955), on)
        }
    }
    g.rect(0.0, y, W, H, 0.0, rgb(0x5E3E22), 1.0)
    g.rect(0.0, y, W, 8.0, 0.0, rgb(0x8A5E36), 1.0)
    let beat: Double = 0.88 + 0.12 * sin(t * 6.0)
    g.glow(W * 0.5, y - 60.0, 230.0 * (0.4 + 0.6 * p), rgb(0xFFCF70), 0.75 * beat)
    openBook(g, W * 0.5, y + 40.0, 1.25, t)
    let a = g.at(W * 0.5, y - 12.0, 1.4)
    a.shape([-30, -8, 26, -8, 44, -18, 40, -4, 18, 10, -18, 10], 0.0, 0.0, 1.0, 1.0, rgb(0xD9AE4C), 1.0)
    a.curve(-30.0, -6.0, -48.0, -14.0, -30.0, 6.0, 4.0, rgb(0xC9A24B), 1.0)
    flame(a, 43.0, -18.0, 0.42, t, rgb(0xFFB347), rgb(0xFFF3C4), 1.0)
}

func scene_fatimah(_ g: Pen, _ W: Double, _ H: Double, _ t: Double, _ p: Double) {
    // White flowers opening under a full sky.
    let y = H * 0.76
    g.sky(W, H, rgb(0x0A1838), rgb(0x3D5E94), rgb(0xE7C6D6))
    stars(g, W, H * 0.6, t, 1.0)
    g.oval(W * 0.5, H * 0.26, 46.0, 46.0, rgb(0xFFF8E6), 1.0)
    g.glow(W * 0.5, H * 0.26, 170.0, rgb(0xFFF8E6), 0.55)
    ridge(g, W, y, 60.0, 50.0, 0.012, rgb(0x33507E), 1.0)
    g.rect(0.0, y - 4.0, W, H, 0.0, rgb(0x1F4F52), 1.0)
    for i in 0..<9 {
        let n = Double(i)
        let near = wrap(n * 0.41, 1.0)
        let fx: Double = W * (0.08 + 0.105 * n)
        let fy: Double = y + 10.0 + near * 90.0
        let s = 0.8 + near * 0.7
        let sway: Double = sin(t * 0.9 + n) * 6.0
        let f = g.at(fx, fy, s)
        let open: Double = max(0.0, min(1.0, p * 1.9 - n * 0.09))
        f.curve(0.0, 40.0, -5.0, 0.0, sway, -46.0, 4.0, rgb(0x3E9A70), 1.0)
        f.curve(0.0, 10.0, 20.0, 0.0, 30.0, -14.0, 6.0, rgb(0x3E9A70), 1.0)
        f.glow(sway, -50.0, 44.0, rgb(0xFFF8E6), 0.45 * open)
        for k in 0..<6 {
            let q = Double(k) * 1.047 + 0.3
            let px: Double = sway + cos(q) * 13.0 * open
            let py: Double = -50.0 + sin(q) * 11.0 * open
            f.oval(px, py, 6.0 + 7.0 * open, 5.0 + 6.0 * open, rgb(0xFFFDF8), 1.0)
        }
        f.oval(sway, -50.0, 7.0, 6.0, rgb(0xF2C14E), 1.0)
    }
    for i in 0..<18 {
        let n = Double(i)
        let up: Double = wrap(t * 0.10 + n * 0.21, 1.0)
        g.oval(wrap(n * 53.0, W) + sin(t + n) * 12.0, y + 60.0 - up * H * 0.5, 2.4, 2.4, rgb(0xFFF8E6), p * (1.0 - up))
    }
}

func scene_musab(_ g: Pen, _ W: Double, _ H: Double, _ t: Double, _ p: Double) {
    // House after house lights up across the city.
    nightSky(g, W, H, t)
    let y = H * 0.50
    g.glow(W * 0.5, y + 40.0, 220.0, rgb(0xFFCF70), 0.45 * p)
    ridge(g, W, y, 20.0, 60.0, 0.012, rgb(0x103C48), 1.0)
    for i in 0..<4 {
        let row = Double(i)
        for k in 0..<7 {
            let n = Double(k)
            let order: Double = (row * 7.0 + n) / 28.0
            let on: Double = max(0.0, min(1.0, (p - order * 0.8) * 7.0))
            let s = 0.85 + row * 0.25
            let hx: Double = W * 0.5 + (n - 3.0) * 62.0 * s - 24.0 + wrap(row, 2.0) * 24.0
            let hy: Double = y + 24.0 + row * 58.0
            let w = g.at(hx, hy, s)
            house(w, 0.0, 0.0, 46.0, 40.0 + wrap(n * 23.0 + row * 11.0, 26.0), k, mix(rgb(0x23525E), rgb(0x4F8088), row / 4.0), mix(rgb(0x183F4B), rgb(0x35636C), row / 4.0), on)
            w.glow(23.0, -20.0, 40.0, rgb(0xFFCF70), 0.45 * on)
        }
    }
    dune(g, W, H, y + 214.0, 30.0, rgb(0x0A2C38))
    g.glow(W * 0.5, H * 0.90, 110.0, rgb(0xFFE296), 0.6 * p)
    openBook(g, W * 0.5, H * 0.87, 0.9, t)
}

func scene_sadmuadh(_ g: Pen, _ W: Double, _ H: Double, _ t: Double, _ p: Double) {
    // The palm groves of the Ansar under a sky full of falling stars.
    let y = H * 0.74
    g.sky(W, H, rgb(0x050C28), rgb(0x1B4A7C), rgb(0xE9B98A))
    stars(g, W, H * 0.7, t, 1.0)
    for i in 0..<9 {
        let n = Double(i)
        let go: Double = wrap(t * 0.22 + n * 0.37, 1.0)
        let sx: Double = W * (0.15 + 0.12 * n) + 90.0 - go * 170.0
        let sy: Double = H * 0.02 + wrap(n * 41.0, H * 0.16) + go * H * 0.40
        let a = sin(go * 3.14) * p
        g.curve(sx, sy, sx + 32.0, sy - 28.0, sx + 66.0, sy - 58.0, 2.6, rgb(0xFFF3C4), a * 0.8)
        g.glow(sx, sy, 15.0, rgb(0xFFF6DD), a)
    }
    g.glow(W * 0.5, y, 230.0, rgb(0xFFD98A), 0.6 * p)
    ridge(g, W, y, 60.0, 50.0, 0.012, rgb(0x2A4A70), 1.0)
    dune(g, W, H, y - 4.0, 120.0, rgb(0x1C4860))
    for i in 0..<7 {
        let n = Double(i)
        palm(g, W * (0.02 + 0.155 * n), y + 24.0 + wrap(n * 17.0, 30.0), 1.35 + wrap(n * 0.31, 0.4), t + n, rgb(0x0F4B44), rgb(0x3A2E22))
    }
    dune(g, W, H, y + 66.0, 320.0, rgb(0x0B3340))
}

func scene_tawhid(_ g: Pen, _ W: Double, _ H: Double, _ t: Double, _ p: Double) {
    // Many lights fade. One dawn remains.
    let cx = W * 0.5
    let y = H * 0.62
    g.sky(W, H, mix(rgb(0x03111C), rgb(0x0B4A66), p), mix(rgb(0x072B39), rgb(0x5FB0B6), p), mix(rgb(0x0E3A46), rgb(0xFFE9B0), p))
    stars(g, W, H * 0.6, t, 1.0 - p * 0.9)
    rays(g, cx, y, H * 0.95, t, rgb(0xFFF6DD), 0.26 * p)
    g.glow(cx, y, 260.0 * (0.3 + 0.7 * p), rgb(0xFFF3C4), 0.95)
    g.oval(cx, y, 58.0 * (0.4 + 0.6 * p), 58.0 * (0.4 + 0.6 * p), rgb(0xFFFBEE), 1.0)
    ridge(g, W, y + 26.0, 30.0, 40.0, 0.012, mix(rgb(0x0C3642), rgb(0x4E8F92), p), 1.0)
    waves(g, W, H, y + 40.0, 4.0, t * 0.7, mix(rgb(0x0A2C38), rgb(0x2B7F8C), p), 1.0)
    for i in 0..<14 {
        let n = Double(i)
        let half: Double = 56.0 - n * 2.4 + sin(t * 1.4 + n) * 8.0
        g.curve(cx - half, y + 54.0 + n * 14.0, cx, y + 57.0 + n * 14.0, cx + half, y + 54.0 + n * 14.0, 3.0, rgb(0xFFF3C4), 0.7 * p * (1.0 - n / 16.0))
    }
}

func scene_jibrilhadith(_ g: Pen, _ W: Double, _ H: Double, _ t: Double, _ p: Double) {
    // Three levels, each lit after the last.
    nightSky(g, W, H, t)
    let cx = W * 0.5
    let y = H * 0.82
    for i in 0..<3 {
        let n = Double(i)
        let on = max(0.0, min(1.0, p * 3.4 - n))
        let w = 300.0 - n * 84.0
        let ty = y - n * 92.0
        let c: RGB = i == 0 ? rgb(0x1D5E8C) : (i == 1 ? rgb(0x1D7A78) : rgb(0xC9A24B))
        g.glow(cx, ty - 40.0, w * 0.7, rgb(0xFFE296), 0.40 * on)
        g.rect(cx - w * 0.5, ty - 78.0, w, 82.0, 4.0, mix(rgb(0x0C2F3B), c, 0.25 + 0.75 * on), 1.0)
        g.rect(cx - w * 0.5 - 8.0, ty - 84.0, w + 16.0, 10.0, 3.0, mix(rgb(0x143F4B), rgb(0xE2B955), on), 1.0)
        let doors = 5.0 - n * 2.0
        for k in 0..<5 {
            let d = Double(k)
            if d < doors {
                let dx: Double = cx + (d - (doors - 1.0) * 0.5) * 54.0
                arch(g, dx, ty + 2.0, 32.0, 60.0, mix(rgb(0x0A2630), rgb(0xFFF0BE), on), 1.0)
            }
        }
    }
    let last = max(0.0, min(1.0, p * 3.4 - 2.4))
    rays(g, cx, y - 292.0, H * 0.5, t, rgb(0xFFF3C4), 0.18 * last)
    g.glow(cx, y - 292.0, 120.0, rgb(0xFFF3C4), 0.9 * last)
    g.shape([0, -26, 7, -7, 26, 0, 7, 7, 0, 26, -7, 7, -26, 0, -7, -7], cx, y - 292.0, 1.0 + 0.1 * sin(t * 2.0), 1.0 + 0.1 * sin(t * 2.0), rgb(0xFFF6DD), last)
    g.rect(0.0, y + 4.0, W, H, 0.0, rgb(0x0A2C38), 1.0)
}

func scene_sunnah(_ g: Pen, _ W: Double, _ H: Double, _ t: Double, _ p: Double) {
    // One straight path, with others leading off it.
    let y = H * 0.40
    let cx = W * 0.5
    g.sky(W, H, rgb(0x06182C), rgb(0x23708A), rgb(0xFBE0A2))
    rays(g, cx, y, H * 0.6, t, rgb(0xFFF3C4), 0.20 * p)
    g.glow(cx, y, 170.0, rgb(0xFFF3C4), 0.95 * p)
    ridge(g, W, y + 6.0, 160.0, 30.0, 0.013, rgb(0x3A7480), 1.0)
    g.rect(0.0, y + 4.0, W, H, 0.0, rgb(0xB98F5A), 1.0)
    for i in 0..<4 {
        let n = Double(i)
        let side = wrap(n, 2.0) < 1.0 ? -1.0 : 1.0
        let sy: Double = y + 60.0 + n * 70.0
        g.curve(cx, sy + 60.0, cx + side * 60.0, sy + 20.0, cx + side * (W * 0.62), sy - 10.0 + n * 8.0, 12.0 + n * 5.0, rgb(0x8A6A42), 0.85)
    }
    g.shape([cx - 5.0, y + 4.0, cx + 5.0, y + 4.0, cx + 84.0, H + 10.0, cx - 84.0, H + 10.0], 0.0, 0.0, 1.0, 1.0, rgb(0xFFF0C8), 1.0)
    for i in 0..<9 {
        let q: Double = wrap(Double(i) / 9.0 + t * 0.08, 1.0)
        let e = q * q
        let py: Double = y + 8.0 + e * (H - y)
        let s = 2.0 + e * 22.0
        g.shape([-0.9, 0.5, 0, -0.5, 0.9, 0.5, 0.5, 0.5, 0, -0.05, -0.5, 0.5], cx, py, s, s, rgb(0xC9A24B), p * q)
    }
    for i in 0..<5 {
        let q = Double(i) / 5.0
        let e = 0.06 + q * q
        for k in 0..<2 {
            let side = k < 1 ? -1.0 : 1.0
            lantern(g, cx + side * (14.0 + e * 118.0), y + 2.0 + e * (H - y) - 46.0 * (0.3 + e), 0.3 + e * 1.1, t + q)
        }
    }
}

/// The moment a token is won: a bolt from the top of the screen.
func drawBolt(_ g: Pen, _ W: Double, _ H: Double, _ seed: Double, _ a: Double) {
    let end = H * 0.46
    var x = W * 0.5 + 60.0
    var y = -10.0
    var points: [Double] = [x, y]
    for i in 0..<9 {
        let n = Double(i) + 1.0
        let kick: Double = sin(n * 12.9 + seed) * 46.0 * (1.0 - n / 9.0)
        x = W * 0.5 + kick
        y = end * n / 9.0
        points.append(x)
        points.append(y)
    }
    for i in 0..<9 {
        let k = i * 2
        g.curve(points[k], points[k + 1], points[k], points[k + 1], points[k + 2], points[k + 3], 26.0, rgb(0xFFE296), a * 0.25)
        g.curve(points[k], points[k + 1], points[k], points[k + 1], points[k + 2], points[k + 3], 11.0, rgb(0xFFF3C4), a * 0.7)
        g.curve(points[k], points[k + 1], points[k], points[k + 1], points[k + 2], points[k + 3], 4.5, rgb(0xFFFFFF), a)
        if i == 2 || i == 4 || i == 6 {
            let side = i == 4 ? -1.0 : 1.0
            g.curve(points[k], points[k + 1], points[k] + side * 40.0, points[k + 1] + 20.0, points[k] + side * 74.0, points[k + 1] + 74.0, 3.0, rgb(0xFFF6DD), a * 0.8)
        }
    }
    g.glow(W * 0.5, end, 220.0, rgb(0xFFF6DD), a)
}

/// Picks the scene for a chapter.
func drawToken(_ id: String, _ g: Pen, _ W: Double, _ H: Double, _ t: Double, _ p: Double) {
    switch id {
    case "nuh": scene_nuh(g, W, H, t, p)
    case "ibrahim": scene_ibrahim(g, W, H, t, p)
    case "musa": scene_musa(g, W, H, t, p)
    case "isa": scene_isa(g, W, H, t, p)
    case "revelation": scene_revelation(g, W, H, t, p)
    case "hijrah": scene_hijrah(g, W, H, t, p)
    case "badr": scene_badr(g, W, H, t, p)
    case "trench": scene_trench(g, W, H, t, p)
    case "abubakr": scene_abubakr(g, W, H, t, p)
    case "umar": scene_umar(g, W, H, t, p)
    case "uthman": scene_uthman(g, W, H, t, p)
    case "ali": scene_ali(g, W, H, t, p)
    case "talhah": scene_talhah(g, W, H, t, p)
    case "zubayr": scene_zubayr(g, W, H, t, p)
    case "abdurrahman": scene_abdurrahman(g, W, H, t, p)
    case "sad": scene_sad(g, W, H, t, p)
    case "said": scene_said(g, W, H, t, p)
    case "abuubaydah": scene_abuubaydah(g, W, H, t, p)
    case "yunus": scene_yunus(g, W, H, t, p)
    case "anas": scene_anas(g, W, H, t, p)
    case "bilal": scene_bilal(g, W, H, t, p)
    case "khadijah": scene_khadijah(g, W, H, t, p)
    case "adam": scene_adam(g, W, H, t, p)
    case "yusuf": scene_yusuf(g, W, H, t, p)
    case "sulayman": scene_sulayman(g, W, H, t, p)
    case "aisha": scene_aisha(g, W, H, t, p)
    case "fatimah": scene_fatimah(g, W, H, t, p)
    case "musab": scene_musab(g, W, H, t, p)
    case "sadmuadh": scene_sadmuadh(g, W, H, t, p)
    case "tawhid": scene_tawhid(g, W, H, t, p)
    case "jibrilhadith": scene_jibrilhadith(g, W, H, t, p)
    case "sunnah": scene_sunnah(g, W, H, t, p)
    default: nightSky(g, W, H, t)
    }
}
