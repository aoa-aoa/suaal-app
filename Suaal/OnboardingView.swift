import SwiftUI

/// Getting to know someone in a few light steps. No quiz, no unit names and no
/// step numbers. The answers choose a first story, and the last page says why.
struct OnboardingView: View {
    @Environment(Store.self) private var store

    private enum Step: Int, CaseIterable {
        case welcome, name, reason, level, theme, people, time, depth, reminder, when, ready
    }

    private struct Choice: Identifiable {
        let id: String
        let title: String
        let icon: String
    }

    private static let reasons = [
        Choice(id: "learn", title: "I want to know my deen better", icon: "book.fill"),
        Choice(id: "scroll", title: "Something better than scrolling", icon: "iphone"),
        Choice(id: "family", title: "Something to do with my family", icon: "house.fill"),
        Choice(id: "teach", title: "I want to pass it on to others", icon: "person.2.fill"),
    ]
    private static let levels = [
        Choice(id: "new", title: "They're new to me", icon: "leaf.fill"),
        Choice(id: "some", title: "I know a few of them", icon: "book.fill"),
        Choice(id: "grew", title: "I grew up hearing them", icon: "moon.stars.fill"),
        Choice(id: "tell", title: "I could tell them myself", icon: "books.vertical.fill"),
    ]
    private static let themes = Library.moods.prefix(4).map { Choice(id: $0.id, title: $0.title, icon: $0.icon) }
    private static let people = [
        Choice(id: "family", title: "My family", icon: "house.fill"),
        Choice(id: "friends", title: "Friends", icon: "person.3.fill"),
        Choice(id: "solo", title: "Just me", icon: "person.fill"),
        Choice(id: "learn", title: "I'm mainly here to learn", icon: "book.fill"),
    ]
    private static let times = [
        Choice(id: "5", title: "5 minutes", icon: "cup.and.saucer.fill"),
        Choice(id: "10", title: "10 minutes", icon: "clock.fill"),
        Choice(id: "15", title: "15 minutes or more", icon: "hourglass"),
    ]

    @State private var step: Step = .welcome
    @State private var forward = true
    @State private var name = ""
    @State private var reason = ""
    @State private var level = ""
    @State private var theme = ""
    @State private var playsWith = ""
    @State private var minutes = ""
    @State private var depth = 1
    @State private var reminder = Reminder(often: .daily)
    @State private var pick = 0
    @FocusState private var typing: Bool

    /// The colours of Nuh's window, then of the story picked for them.
    private var wall: World { step == .ready ? World.of(matchChapter) : World.of(Library.chapters[0]) }

    private var firstName: String { name.trimmingCharacters(in: .whitespacesAndNewlines) }

    var body: some View {
        ZStack {
            wall.wall.ignoresSafeArea().animation(.easeInOut(duration: 0.6), value: wall)
            VStack(spacing: Space.md) {
                topBar
                GeometryReader { geo in
                    ScrollView {
                        VStack(spacing: Space.md) { page }
                            .id(step)
                            .transition(slide)
                            .padding(.horizontal, Space.lg)
                            .frame(maxWidth: maxContentWidth)
                            .frame(maxWidth: .infinity, minHeight: geo.size.height, alignment: .top)
                    }
                    .scrollBounceBehavior(.basedOnSize)
                    .scrollIndicators(.hidden)
                    .scrollDismissesKeyboard(.interactively)
                }
                footer
                    .padding(.horizontal, Space.lg)
                    .frame(maxWidth: maxContentWidth)
            }
            .padding(.bottom, Space.sm)
        }
        .simultaneousGesture(swipe)
        .environment(\.colorScheme, .light)
        .preferredColorScheme(.dark)
    }

    private var slide: AnyTransition {
        .asymmetric(
            insertion: .move(edge: forward ? .trailing : .leading).combined(with: .opacity),
            removal: .move(edge: forward ? .leading : .trailing).combined(with: .opacity)
        )
    }

    private var swipe: some Gesture {
        DragGesture(minimumDistance: 24)
            .onEnded { value in
                let dx = value.translation.width
                let sideways = abs(dx) > abs(value.translation.height) * 1.5
                if sideways && dx < -70 && canContinue && step != .ready { next() }
                if sideways && dx > 70 { back() }
            }
    }

    private var topBar: some View {
        HStack(spacing: Space.md) {
            if step == .welcome {
                Spacer()
            } else {
                RoundButton(icon: "chevron.left", label: "Back") { back() }
                ProgressBar(value: Double(step.rawValue) / Double(Step.allCases.count - 1), color: Palette.gold, track: Palette.white.opacity(0.25))
            }
        }
        .frame(height: 44)
        .padding(.horizontal, Space.lg)
        .padding(.top, Space.xs)
    }

    // MARK: Pages

    @ViewBuilder private var page: some View {
        switch step {
        case .welcome: welcome
        case .name: namePage
        case .reason: choices(firstName.isEmpty ? "What brings you here?" : "Nice to meet you, \(firstName). What brings you here?", Self.reasons, $reason)
        case .level: choices("How well do you know the stories of our prophets and the Sahaba?", Self.levels, $level)
        case .theme: choices("Which of these could you use more of right now?", Self.themes, $theme)
        case .people: choices("Suaal has Islamic games too. Who will you play them with?", Self.people, $playsWith)
        case .time: choices("How much time do you have on a normal day?", Self.times, $minutes)
        case .depth: depthPage
        case .reminder: reminderPage
        case .when: whenPage
        case .ready: readyPage
        }
    }

    private var welcome: some View {
        VStack(spacing: Space.md) {
            StoryWindow(art: "nuh", frame: wall.frame, sill: Color.white.opacity(0.18))
                .frame(width: 252, height: 318)
            displayText("Suaal", size: 58).foregroundStyle(Palette.white).padding(.top, Space.sm).accessibilityAddTraits(.isHeader)
            Txt("The stories of the prophets and Companions. Listen, answer, and light every window.", .body, color: Palette.white, align: .center)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, Space.xs)
    }

    private var namePage: some View {
        VStack(spacing: Space.md) {
            prompt("Salam. What should we call you?")
            NameField(name: $name)
                .submitLabel(.continue)
                .focused($typing)
                .onSubmit { next() }
        }
    }

    private func prompt(_ line: String) -> some View {
        displayText(line, size: 32)
            .foregroundStyle(Palette.white)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.vertical, Space.xs)
            .accessibilityAddTraits(.isHeader)
    }

    private func choices(_ line: String, _ options: [Choice], _ picked: Binding<String>) -> some View {
        VStack(spacing: Space.sm) {
            prompt(line)
            ForEach(options) { option in
                OptionRow(title: option.title, icon: option.icon, selected: picked.wrappedValue == option.id) {
                    picked.wrappedValue = option.id
                    pick = 0
                }
            }
        }
    }

    private var depthPage: some View {
        VStack(spacing: Space.sm) {
            prompt("How do you like your stories?")
            DepthOptions(depth: $depth)
            Txt("You can change this at any time.", .small, color: Palette.white)
        }
    }

    private var reminderPage: some View {
        VStack(spacing: Space.sm) {
            prompt("How often should we remind you?")
            HowOftenOptions(reminder: $reminder)
        }
    }

    private var whenPage: some View {
        VStack(spacing: Space.sm) {
            prompt(reminder.often == .weekly ? "Which days suit you, and when?" : "What time suits you?")
            WhenOptions(reminder: $reminder)
            Txt("You can change this at any time.", .small, color: Palette.white)
        }
    }

    // MARK: The first story, and why

    /// The free stories, the ones for their theme first. Nobody is sent to a
    /// story they can't open.
    private var matches: [MoodStory] {
        let themed = Library.moods.first { $0.id == theme }?.stories ?? []
        var out: [MoodStory] = []
        for story in themed + Library.moods.flatMap(\.stories) {
            guard let chapter = Library.chapter(story.chapter), store.canOpen(chapter) else { continue }
            if !out.contains(where: { $0.chapter == story.chapter }) { out.append(story) }
        }
        return out.isEmpty ? Library.moods[0].stories : out
    }

    private var match: MoodStory { matches[pick % matches.count] }

    /// Whether the story shown really is one of their theme's.
    private var onTheme: Bool {
        Library.moods.first { $0.id == theme }?.stories.contains(match) ?? false
    }

    private var matchChapter: Chapter { Library.chapter(match.chapter) ?? Library.chapters[0] }

    private var themeWord: String {
        Self.themes.first { $0.id == theme }?.title.lowercased() ?? "patience"
    }

    private var whyLine: String {
        if onTheme { return "You said you could use more \(themeWord). \(match.because)" }
        return match.because
    }

    private var levelLine: String {
        if onTheme { return "It's a lovely one to begin with." }
        if pick == 0 { return "Our stories about \(themeWord) are in the full version. This one is free, and a lovely one to begin with." }
        return "Here's another one you can read for free."
    }

    private var readyPage: some View {
        VStack(spacing: Space.sm) {
            prompt(firstName.isEmpty ? "Here’s your first story." : "\(firstName), here’s your first story.")
            CardBox {
                HStack(spacing: Space.md) {
                    StoryWindow(art: Painting.name(for: matchChapter, lit: false), frame: World.of(matchChapter).frame, thickness: 6, sillHeight: 6, overhang: 4)
                        .frame(width: 96, height: 120)
                    VStack(alignment: .leading, spacing: 2) {
                        Txt(matchChapter.title, .title)
                        Txt(matchChapter.subtitle, .small, color: Palette.muted)
                    }
                }
                Txt("Why this one?", .bodyStrong, color: Palette.goldDeep)
                Txt(whyLine, .body)
                Txt(levelLine, .body, color: Palette.muted)
                Button {
                    withAnimation(.easeInOut(duration: 0.25)) { pick += 1 }
                } label: {
                    Text(verbatim: "Show me a different one")
                        .font(TextStyle.bodyStrong.font)
                        .foregroundStyle(Palette.green)
                        .frame(maxWidth: .infinity, minHeight: 44)
                }
                .buttonStyle(PressStyle())
            }
        }
    }

    // MARK: Footer

    private var canContinue: Bool {
        switch step {
        case .reason: return !reason.isEmpty
        case .level: return !level.isEmpty
        case .theme: return !theme.isEmpty
        case .people: return !playsWith.isEmpty
        case .time: return !minutes.isEmpty
        default: return true
        }
    }

    @ViewBuilder private var footer: some View {
        switch step {
        case .welcome:
            AppButton("Let's begin", action: next)
        case .name:
            AppButton(firstName.isEmpty ? "Skip" : "Continue", action: next)
        case .when:
            AppButton("Continue") {
                store.setReminder(reminder)
                next()
            }
        case .ready:
            AppButton("Enter Suaal", action: finish)
        default:
            AppButton("Continue", disabled: !canContinue, action: next)
        }
    }

    // MARK: Moving around

    private func go(_ raw: Int) {
        guard let to = Step(rawValue: raw) else { return }
        typing = false
        forward = raw > step.rawValue
        withAnimation(.spring(duration: 0.55)) { step = to }
    }

    /// The day and time page is skipped when they don't want a reminder.
    private var skipsWhen: Bool { reminder.often == .never }

    private func next() {
        if step == .reminder && skipsWhen { store.setReminder(reminder) }
        go(step.rawValue + (step == .reminder && skipsWhen ? 2 : 1))
    }

    private func back() { go(step.rawValue - (step == .ready && skipsWhen ? 2 : 1)) }

    private func finish() {
        var d = store.data
        d.name = firstName
        d.reason = reason
        d.level = level
        d.theme = theme
        d.playsWith = playsWith
        d.minutes = Int(minutes) ?? 10
        d.depth = depth
        d.firstChapter = match.chapter
        d.onboarded = true
        store.data = d
    }
}

struct DepthOptions: View {
    @Binding var depth: Int

    var body: some View {
        VStack(spacing: Space.sm) {
            OptionRow(title: "The short version", icon: "text.alignleft", selected: depth == 0) { depth = 0 }
            OptionRow(title: "The full story", icon: "book.fill", selected: depth > 0) { depth = 1 }
        }
    }
}
