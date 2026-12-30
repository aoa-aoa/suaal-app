import SwiftUI

/// The offer. Shown once after onboarding, and again when someone on the free
/// version taps something locked. It shows what they tapped, what stays free
/// and the exact charge, and free is always one clear tap away.
struct PaywallView: View {
    var offer: Offer? = nil
    let onClose: () -> Void
    @Environment(Store.self) private var store
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var yearly = true
    @State private var demo = false

    private let paper = Paper(
        page: Color(hex: 0xF3EADB), card: .white, ink: Color(hex: 0x2A2430), sub: Color(hex: 0x5F5560), line: Color(hex: 0xDCCDB6),
        link: World.dusk.wall, mark: Lamp.amber, button: World.dusk.wall, buttonText: Lamp.cream, wrong: Color(hex: 0x8A3324)
    )

    private var locked: Int { Library.chapters.count - Library.units[0].chapters.count }

    private var title: String {
        if let chapter = offer?.chapter { return "Open \(chapter.title) and \(locked - 1) more stories" }
        return offer?.id ?? "Open \(locked) more stories"
    }

    private var art: String? {
        if let chapter = offer?.chapter { return Painting.name(for: chapter, lit: false) }
        return offer?.id.contains("game") == true || offer?.id.contains("Family") == true ? "family" : "hijrah"
    }

    var body: some View {
        GeometryReader { geo in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    Painting(name: art)
                        .frame(height: max(110, min(230, geo.size.height - 520)) + geo.safeAreaInsets.top)
                    VStack(alignment: .leading, spacing: 0) {
                        displayText(title, size: 34)
                            .fixedSize(horizontal: false, vertical: true)
                            .accessibilityAddTraits(.isHeader)
                        Text(verbatim: "\(offer?.chapter == nil && offer != nil ? "Also \(locked) more stories, " : "Also ")Family Night and all five games. Your five free stories and the daily question stay free.")
                            .font(.system(.body))
                            .foregroundStyle(paper.sub)
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(.top, 6)
                        VStack(spacing: 10) {
                            plan("Yearly", "About £2.50 a month", "£29.99 a year", yearly) { yearly = true }
                            plan("Monthly", nil, "£4.99 a month", !yearly) { yearly = false }
                        }
                        .padding(.top, 16)
                        PageButton("Subscribe for \(yearly ? "£29.99 a year" : "£4.99 a month")", paper: paper) {
                            store.data.paid = true
                            Haptic.good()
                            onClose()
                        }
                        .padding(.top, 14)
                        Text(verbatim: "Renews every \(yearly ? "year" : "month") until you cancel. This is a demo, so nothing is charged yet.")
                            .font(.system(.footnote))
                            .foregroundStyle(paper.sub)
                            .multilineTextAlignment(.center)
                            .fixedSize(horizontal: false, vertical: true)
                            .frame(maxWidth: .infinity)
                            .padding(.top, 8)
                        Button(action: onClose) {
                            Text(verbatim: "Carry on for free").font(.system(.body, weight: .semibold)).frame(maxWidth: .infinity, minHeight: 48)
                        }
                        .padding(.top, 8)
                        HStack(spacing: 12) {
                            ForEach(["Restore", "Terms", "Privacy"], id: \.self) { name in
                                Button { demo = true } label: {
                                    Text(verbatim: name).font(.system(.footnote, weight: .semibold)).foregroundStyle(paper.sub).frame(minWidth: 72, minHeight: 44)
                                }
                            }
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 16)
                    .frame(maxWidth: maxContentWidth)
                    .frame(maxWidth: .infinity)
                }
                .padding(.top, -geo.safeAreaInsets.top)
            }
            .scrollBounceBehavior(.basedOnSize)
            .overlay(alignment: .topLeading) {
                Button(action: onClose) {
                    Image(systemName: "xmark").iconSize(.body, .bold).frame(minWidth: 44, minHeight: 44).background(paper.page, in: Circle())
                }
                .accessibilityLabel("Close")
                .padding(.leading, 18)
                .padding(.top, 4)
            }
        }
        .foregroundStyle(paper.ink)
        .background(paper.page.ignoresSafeArea())
        .preferredColorScheme(.dark)        // white clock over the painting
        .alert("Not in the demo yet", isPresented: $demo) { Button("OK", role: .cancel) {} } message: {
            Text("This will work once payments are set up.")
        }
    }

    private func plan(_ name: String, _ note: String?, _ price: String, _ on: Bool, _ action: @escaping () -> Void) -> some View {
        let shape = RoundedRectangle(cornerRadius: 16, style: .continuous)
        let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 2)) : AnyLayout(HStackLayout(spacing: 8))
        return Button {
            Haptic.tap()
            action()
        } label: {
            HStack(spacing: 12) {
                Circle().strokeBorder(on ? paper.button : paper.sub, lineWidth: on ? 7 : 2).frame(width: 24, height: 24)
                layout {
                    VStack(alignment: .leading, spacing: 1) {
                        Text(verbatim: name).font(.system(.body))
                        if let note { Text(verbatim: note).font(.system(.footnote)).foregroundStyle(paper.sub) }
                    }
                    if !typeSize.isAccessibilitySize { Spacer(minLength: 0) }
                    Text(verbatim: price).font(.system(.body, weight: .bold))
                }
                Spacer(minLength: 0)
            }
            .multilineTextAlignment(.leading)
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity, minHeight: 60)
            .background(paper.card, in: shape)
            .overlay(shape.strokeBorder(on ? paper.button : paper.line, lineWidth: on ? 3 : 1.5))
        }
        .buttonStyle(PressStyle())
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(on ? [.isButton, .isSelected] : .isButton)
    }
}

/// Why the offer opened: a locked story, or something else in a few words.
struct Offer: Identifiable {
    let id: String
    var chapter: Chapter? = nil

    init(id: String) { self.id = id }

    init(_ chapter: Chapter) {
        id = chapter.id
        self.chapter = chapter
    }
}

extension View {
    /// Opens the offer when `offer` is set.
    func offer(_ offer: Binding<Offer?>) -> some View {
        fullScreenCover(item: offer) { item in
            PaywallView(offer: item) { offer.wrappedValue = nil }
        }
    }
}
