import SwiftUI

/// What an online battle would feel like. The opponent is a demo that runs on
/// the phone, and the screen says so. Real matches need accounts and a server.
struct BattleView: View {
    @Environment(Store.self) private var store

    private enum Stage { case lobby, searching, playing, result }

    @State private var stage: Stage = .lobby
    @State private var questions: [Question] = []
    @State private var index = 0
    @State private var picked: Int?
    @State private var asked = Date()
    @State private var mine = 0
    @State private var theirs = 0
    @State private var search: Task<Void, Never>?

    var body: some View {
        Page(title: "Online Battle", camp: true) {
            switch stage {
            case .lobby: lobby
            case .searching: searching
            case .playing: playing
            case .result: result
            }
        } footer: {
            footer
        }
        .animation(.spring(duration: 0.4), value: stage)
        .onDisappear { search?.cancel() }
    }

    @ViewBuilder private var lobby: some View {
        Txt("Five questions. Up to 100 points each, and faster answers score more.", .body)
        CardBox(fill: Palette.goldSoft, border: Palette.gold) {
            Txt("Demo mode", .bodyStrong)
            Txt("You'll play a computer opponent for now. Playing real people needs accounts, which come after the mock-up.", .small)
        }
    }

    private var searching: some View {
        VStack(spacing: Space.lg) {
            SamiView(size: 190)
            Txt("Finding an opponent", .title, align: .center)
            ProgressView().tint(Palette.gold).controlSize(.large)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, Space.xxl)
    }

    @ViewBuilder private var playing: some View {
        HStack(spacing: Space.sm) {
            WordTile(label: "YOU", word: "\(mine)")
            WordTile(label: "DEMO", word: "\(theirs)")
        }
        if index < questions.count {
            HStack {
                Txt("Question \(index + 1) of \(questions.count)", .heading)
                Spacer()
                if picked == nil {
                    CountdownRing(seconds: 15) { answer(-1) }.id(index)
                }
            }
            QuestionCard(question: questions[index], picked: picked) { answer($0) }
                .id(index)
        }
    }

    @ViewBuilder private var result: some View {
        VStack(spacing: Space.md) {
            SamiView(size: 180, happy: mine >= theirs)
            Txt(resultLine, .hero, align: .center)
        }
        .frame(maxWidth: .infinity)
        HStack(spacing: Space.sm) {
            WordTile(label: "YOU", word: "\(mine)")
            WordTile(label: "DEMO", word: "\(theirs)")
        }
        Txt("Any you missed are waiting in Revisit questions on the home page.", .small, color: Palette.muted)
    }

    private var resultLine: String {
        if mine == theirs { return "A draw!" }
        return mine > theirs ? "You won!" : "So close. Rematch?"
    }

    @ViewBuilder private var footer: some View {
        switch stage {
        case .lobby: AppButton("Find an opponent", icon: "bolt.fill", action: find)
        case .searching: AppButton("Cancel", tone: .light) {
            search?.cancel()
            stage = .lobby
        }
        case .playing: AppButton(index + 1 < questions.count ? "Next question" : "See the result", disabled: picked == nil, action: advance)
        case .result: AppButton("Rematch", icon: "arrow.clockwise", action: find)
        }
    }

    private func find() {
        stage = .searching
        search = Task {
            try? await Task.sleep(for: .seconds(2))
            if Task.isCancelled { return }
            start()
        }
    }

    /// Questions from chapters you've finished come first.
    private func start() {
        let known = Library.questions.filter { q in store.data.done.contains(q.chapter) }.shuffled()
        let others = Library.questions.filter { !known.contains($0) }.shuffled()
        questions = Array((known + others).prefix(5)).shuffled()
        index = 0
        picked = nil
        mine = 0
        theirs = 0
        asked = Date()
        stage = .playing
    }

    private func answer(_ pick: Int) {
        guard picked == nil, index < questions.count else { return }
        let q = questions[index]
        let took = Date().timeIntervalSince(asked)
        picked = pick
        if pick == q.answer { mine += max(40, 100 - Int(took * 4)) }
        if Int.random(in: 0..<10) < 6 { theirs += Int.random(in: 50...90) }
        store.record(q, correct: pick == q.answer)
    }

    private func advance() {
        if index + 1 < questions.count {
            index += 1
            picked = nil
            asked = Date()
        } else {
            store.earn(mine >= theirs ? 15 : 8)
            stage = .result
        }
    }
}
