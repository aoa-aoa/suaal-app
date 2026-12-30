import SwiftUI

/// The offer. Shown once after onboarding, and again when someone on the free
/// version taps something locked. Free is always one clear tap away.
struct PaywallView: View {
    var reason: String? = nil
    let onClose: () -> Void
    @Environment(Store.self) private var store
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var yearly = true

    private struct Perk: Identifiable {
        let id: String
        let icon: String
        let detail: String
    }

    private static let perks = [
        Perk(id: "Every story", icon: "book.fill", detail: "\(Library.units.count) units, \(Library.chapters.count) stories, more on the way"),
        Perk(id: "Every game", icon: "gamecontroller.fill", detail: "Five games, and Family Night"),
        Perk(id: "Your tokens", icon: "circle.hexagongrid.fill", detail: "One to win for every story you finish"),
        Perk(id: "Leaderboards", icon: "trophy.fill", detail: "Worldwide, and leagues with friends"),
        Perk(id: "Revisit questions", icon: "arrow.counterclockwise", detail: "The ones you missed come back"),
    ]

    var body: some View {
        GeometryReader { geo in
            VStack(spacing: Space.md) {
                // The picture keeps its own space, so no words sit on top of it.
                SceneView(day: 0.05, horizon: 0.84, light: UnitPoint(x: 0.88, y: 0.56))
                    .frame(height: min(150, geo.size.height * 0.2) + geo.safeAreaInsets.top)
                    .padding(.top, -geo.safeAreaInsets.top)
                ScrollView {
                    VStack(spacing: Space.md) {
                        header
                        perks
                        if bigText { plans }
                    }
                    .padding(.horizontal, Space.lg)
                    .frame(maxWidth: maxContentWidth)
                    .frame(maxWidth: .infinity)
                }
                .scrollIndicators(.hidden)
                VStack(spacing: Space.xs) {
                    if !bigText { plans.padding(.bottom, Space.xs) }
                    AppButton("Get all of Suaal") {
                        store.data.paid = true
                        Haptic.good()
                        onClose()
                    }
                    Button(action: onClose) {
                        Text(verbatim: reason == nil ? "Continue for free" : "Not now")
                            .font(TextStyle.bodyStrong.font)
                            .foregroundStyle(Palette.white)
                            .frame(maxWidth: .infinity, minHeight: 44)
                    }
                    Txt("Mock-up: nothing is charged. It would renew at \(yearly ? "£29.99 a year" : "£4.99 a month") until cancelled.", .small, color: Palette.goldSoft, align: .center)
                }
                .padding(.horizontal, Space.lg)
                .padding(.bottom, Space.sm)
                .frame(maxWidth: maxContentWidth)
            }
            .frame(maxWidth: .infinity)
        }
        .background(Color(hex: 0x092C38).ignoresSafeArea())
        .preferredColorScheme(.dark)
    }

    /// At the largest text sizes the prices scroll with the page, so that the
    /// buttons still fit.
    private var bigText: Bool { typeSize >= .xxxLarge }

    private var plans: some View {
        HStack(alignment: .top, spacing: Space.sm) {
            PlanBox(title: "Yearly", price: "£29.99", per: "a year", note: "£2.50 a month", selected: yearly) { yearly = true }
            PlanBox(title: "Monthly", price: "£4.99", per: "a month", note: "Stop any time", selected: !yearly) { yearly = false }
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    private var header: some View {
        VStack(spacing: Space.xs) {
            Txt(title, .title, color: Palette.white, align: .center)
            Txt(reason ?? "Unit 1 and the question of the day are yours for free.", .body, color: Palette.goldSoft, align: .center)
        }
        .frame(maxWidth: .infinity)
    }

    private var title: String {
        if reason != nil || store.data.name.isEmpty { return "Open all of Suaal" }
        return "\(store.data.name), open all of Suaal"
    }

    private var perks: some View {
        VStack(alignment: .leading, spacing: Space.sm) {
            ForEach(Self.perks) { perk in
                HStack(spacing: Space.sm) {
                    IconBadge(icon: perk.icon, size: 40)
                    VStack(alignment: .leading, spacing: 1) {
                        Txt(perk.id, .bodyStrong)
                        Txt(perk.detail, .small, color: Palette.muted)
                    }
                    Spacer(minLength: 0)
                }
            }
        }
        .padding(Space.md)
        .background(Palette.card, in: RoundedRectangle(cornerRadius: Radius.lg, style: .continuous))
    }
}

struct PlanBox: View {
    let title: String
    let price: String
    let per: String
    let note: String
    let selected: Bool
    let action: () -> Void

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: Radius.lg, style: .continuous)
        Button {
            Haptic.tap()
            action()
        } label: {
            VStack(alignment: .leading, spacing: 2) {
                HStack {
                    Txt(title, .bodyStrong)
                    Spacer()
                    Image(systemName: selected ? "checkmark.circle.fill" : "circle")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundStyle(selected ? Palette.green : Palette.line)
                }
                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    Txt(price, .title)
                    Txt(per, .small, color: Palette.muted)
                }
                Txt(note, .small, color: Palette.goldDeep)
            }
            .padding(Space.sm)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .background(selected ? Palette.goldSoft : Palette.card, in: shape)
            .overlay(shape.strokeBorder(selected ? Palette.gold : Palette.line, lineWidth: selected ? 3 : 1))
        }
        .buttonStyle(PressStyle())
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}

/// Why the offer opened, so it can say something useful.
struct Offer: Identifiable {
    let id: String
}

extension View {
    /// Opens the offer when `offer` is set.
    func offer(_ offer: Binding<Offer?>) -> some View {
        fullScreenCover(item: offer) { item in
            PaywallView(reason: item.id) { offer.wrappedValue = nil }
        }
    }
}
