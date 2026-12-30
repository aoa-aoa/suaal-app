import SwiftUI

/// A colour we can blend, for the sky changing from night to day.
struct RGB {
    var r: Double
    var g: Double
    var b: Double

    func color(_ a: Double) -> Color { Color(.sRGB, red: r, green: g, blue: b, opacity: a) }
}

func rgb(_ hex: Int) -> RGB {
    RGB(r: Double((hex >> 16) & 0xFF) / 255, g: Double((hex >> 8) & 0xFF) / 255, b: Double(hex & 0xFF) / 255)
}

func mix(_ a: RGB, _ b: RGB, _ f: Double) -> RGB {
    RGB(r: a.r + (b.r - a.r) * f, g: a.g + (b.g - a.g) * f, b: a.b + (b.b - a.b) * f)
}

/// Small drawing helper over Canvas. All the cartoon art is made from these.
struct Pen {
    let ctx: GraphicsContext
    private var ox: Double = 0
    private var oy: Double = 0
    private var k: Double = 1

    init(ctx: GraphicsContext) { self.ctx = ctx }

    /// A pen whose origin has moved to (x, y) and whose units are `scale` times
    /// bigger, so each drawing can use its own simple coordinates.
    func at(_ x: Double, _ y: Double, _ scale: Double) -> Pen {
        var pen = self
        pen.ox = ox + x * k
        pen.oy = oy + y * k
        pen.k = k * scale
        return pen
    }

    private func pt(_ x: Double, _ y: Double) -> CGPoint { CGPoint(x: ox + x * k, y: oy + y * k) }

    private func box(_ x: Double, _ y: Double, _ w: Double, _ h: Double) -> CGRect {
        CGRect(origin: pt(x, y), size: CGSize(width: w * k, height: h * k))
    }

    private func path(_ p: [Double], _ x: Double, _ y: Double, _ sx: Double, _ sy: Double) -> Path {
        var out = Path()
        var i = 0
        while i + 1 < p.count {
            let point = pt(x + p[i] * sx, y + p[i + 1] * sy)
            if i == 0 { out.move(to: point) } else { out.addLine(to: point) }
            i += 2
        }
        out.closeSubpath()
        return out
    }

    func shape(_ p: [Double], _ x: Double, _ y: Double, _ sx: Double, _ sy: Double, _ c: RGB, _ a: Double) {
        ctx.fill(path(p, x, y, sx, sy), with: .color(c.color(a)))
    }

    func outline(_ p: [Double], _ x: Double, _ y: Double, _ sx: Double, _ sy: Double, _ w: Double, _ c: RGB, _ a: Double) {
        ctx.stroke(path(p, x, y, sx, sy), with: .color(c.color(a)), style: StrokeStyle(lineWidth: w * k, lineCap: .round, lineJoin: .round))
    }

    func rect(_ x: Double, _ y: Double, _ w: Double, _ h: Double, _ r: Double, _ c: RGB, _ a: Double) {
        ctx.fill(Path(roundedRect: box(x, y, w, h), cornerRadius: r * k), with: .color(c.color(a)))
    }

    func oval(_ x: Double, _ y: Double, _ rx: Double, _ ry: Double, _ c: RGB, _ a: Double) {
        ctx.fill(Path(ellipseIn: box(x - rx, y - ry, rx * 2, ry * 2)), with: .color(c.color(a)))
    }

    /// A curved stroke with a control point.
    func curve(_ x1: Double, _ y1: Double, _ cx: Double, _ cy: Double, _ x2: Double, _ y2: Double, _ w: Double, _ c: RGB, _ a: Double) {
        var p = Path()
        p.move(to: pt(x1, y1))
        p.addQuadCurve(to: pt(x2, y2), control: pt(cx, cy))
        ctx.stroke(p, with: .color(c.color(a)), style: StrokeStyle(lineWidth: w * k, lineCap: .round))
    }

    func glow(_ x: Double, _ y: Double, _ r: Double, _ c: RGB, _ a: Double) {
        let circle = Path(ellipseIn: box(x - r, y - r, r * 2, r * 2))
        let gradient = Gradient(colors: [c.color(a), c.color(0)])
        ctx.fill(circle, with: .radialGradient(gradient, center: pt(x, y), startRadius: 0, endRadius: r * k))
    }

    /// A centred word.
    func word(_ text: String, _ x: Double, _ y: Double, _ size: Double, _ c: RGB, _ a: Double) {
        let label = Text(verbatim: text)
            .font(.system(size: CGFloat(size * k), weight: .bold, design: .rounded))
            .foregroundStyle(c.color(a))
        ctx.draw(label, at: pt(x, y))
    }

    func sky(_ w: Double, _ h: Double, _ top: RGB, _ mid: RGB, _ low: RGB) {
        let gradient = Gradient(colors: [top.color(1), mid.color(1), low.color(1)])
        ctx.fill(Path(box(0, 0, w, h)), with: .linearGradient(gradient, startPoint: pt(0, 0), endPoint: pt(0, h)))
    }
}

// MARK: - Views

/// The moving Medina backdrop. `day` runs 0 night, 1 dawn, 2 day, 3 golden
/// evening. `shift` slides the layers at different speeds (parallax).
struct SceneView: View, Animatable {
    var day: Double
    var shift: Double = 0
    var horizon: Double = 0.78
    var light: UnitPoint? = nil     // keeps the sun or moon in one spot, clear of any words
    var fps: Double = 30
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var animatableData: AnimatablePair<Double, Double> {
        get { AnimatablePair(day, shift) }
        set {
            day = newValue.first
            shift = newValue.second
        }
    }

    var body: some View {
        let d = day
        let s = shift
        let hz = horizon
        let spot = light ?? UnitPoint(x: 0.78, y: 0.17)
        let fixed = light != nil
        TimelineView(.animation(minimumInterval: 1.0 / fps, paused: reduceMotion)) { timeline in
            let t = timeline.date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: 10000)
            Canvas { ctx, size in
                drawScene(Pen(ctx: ctx), Double(size.width), Double(size.height), t, d, s, hz, Double(spot.x), Double(spot.y), fixed)
            }
        }
        .accessibilityHidden(true)
    }
}

/// The still pond behind the Learn page.
struct OasisView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 24.0, paused: reduceMotion)) { timeline in
            let t = timeline.date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: 10000)
            Canvas { ctx, size in
                drawOasis(Pen(ctx: ctx), Double(size.width), Double(size.height), t)
            }
        }
        .accessibilityHidden(true)
    }
}

/// The desert camp behind the games.
struct CampView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 24.0, paused: reduceMotion)) { timeline in
            let t = timeline.date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: 10000)
            Canvas { ctx, size in
                drawCamp(Pen(ctx: ctx), Double(size.width), Double(size.height), t)
            }
        }
        .accessibilityHidden(true)
    }
}

/// Sami, the Suaal mascot: the logo as a friendly gold character.
struct SamiView: View {
    var size: CGFloat = 120
    var happy = true
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30.0, paused: reduceMotion)) { timeline in
            let t = timeline.date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: 10000)
            Canvas { ctx, area in
                drawSami(Pen(ctx: ctx), Double(area.width) / 2, Double(area.height) / 2, Double(area.height) / 170, t, happy)
            }
        }
        .frame(width: size, height: size)
        .accessibilityLabel("Sami, the Suaal mascot")
    }
}

/// The flat brand symbol. No outline, never recoloured outside the palette.
struct LogoMark: View {
    var height: CGFloat = 80

    var body: some View {
        Canvas { ctx, size in
            let s = Double(size.height) / 128
            let pen = Pen(ctx: ctx)
            pen.shape(logoBody, 0, 0, s, s, rgb(0xC9A24B), 1)
            pen.shape(logoDiamond, 0, 0, s, s, rgb(0xC9A24B), 1)
        }
        .frame(width: height * 0.625, height: height)
        .accessibilityLabel("Suaal")
    }
}
