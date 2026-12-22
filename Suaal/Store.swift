import SwiftUI
import UserNotifications

/// A private league, joined with a code, like in fantasy football.
struct League: Codable, Identifiable, Hashable {
    var id: String { code }
    let code: String
    let name: String
}

/// When to remind them. Any time of day, on any days of the week.
struct Reminder: Codable, Hashable {
    enum HowOften: String, Codable { case daily, weekly, never }

    var often: HowOften = .never
    var days: [Int] = [6]               // 1 is Sunday, 7 is Saturday
    var hour = 20
    var minute = 0

    static let dayNames = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]

    var time: String { String(format: "%02d:%02d", hour, minute) }

    var summary: String {
        switch often {
        case .never: return "Off"
        case .daily: return "Every day at \(time)"
        case .weekly:
            let names = days.sorted().map { Self.dayNames[$0 - 1] }
            return names.joined(separator: ", ") + " at \(time)"
        }
    }
}

/// Everything the mock-up remembers. Saved on the phone only: no account and
/// no server.
struct SaveData: Codable {
    var onboarded = false
    var name = ""
    var reason = ""
    var level = ""
    var theme = ""
    var playsWith = "family"
    var minutes = 10
    var depth = 1                       // 0 short, 1 full, 2 full with every source open
    var firstChapter = ""
    var reminder = Reminder()
    var paid = false                    // the full version
    var sawOffer = false                // the offer at the end of onboarding
    var partsRead: [String: [Int]] = [:]
    var told: [String] = []             // stories they have told someone
    var done: [String] = []             // finished chapter ids
    var points = 0
    var streak = 0
    var lastActive = ""
    var dailyDay = ""
    var dailyPick: Int? = nil
    var toRevisit: [String] = []        // question ids answered wrong
    var leagues: [League] = []
    var rulesSeen: [String] = []        // games that have shown the house rule
}

enum AppTab: Hashable { case home, learn, games, tokens }

@Observable
final class Store {
    var data = SaveData() { didSet { persist() } }
    var tab: AppTab = .home

    private static let saveKey = "suaal.mockup3.v1"

    init() {
        if let raw = UserDefaults.standard.data(forKey: Self.saveKey),
           let saved = try? JSONDecoder().decode(SaveData.self, from: raw) {
            data = saved
        }
    }

    private func persist() {
        if let raw = try? JSONEncoder().encode(data) {
            UserDefaults.standard.set(raw, forKey: Self.saveKey)
        }
    }

    // MARK: Days and streaks

    static func dayKey(_ date: Date = Date()) -> String {
        let f = DateFormatter()
        f.calendar = Calendar(identifier: .gregorian)
        f.locale = Locale(identifier: "en_US_POSIX")
        f.dateFormat = "yyyy-MM-dd"
        return f.string(from: date)
    }

    var today: String { Self.dayKey() }

    var streak: Int {
        let yesterday = Self.dayKey(Date().addingTimeInterval(-86_400))
        return (data.lastActive == today || data.lastActive == yesterday) ? data.streak : 0
    }

    /// Reading, playing or answering all keep the streak going.
    func earn(_ points: Int) {
        var d = data
        if d.lastActive != today {
            d.streak = streak + 1
            d.lastActive = today
        }
        d.points += points
        data = d
    }

    // MARK: Free and full

    /// The free version has the whole of Unit 1, the question of the day and a
    /// reminder. Everything else is seen but locked.
    var isFree: Bool { !data.paid }

    func canOpen(_ unit: LearnUnit) -> Bool { data.paid || unit.id == Library.units[0].id }

    func canOpen(_ chapter: Chapter) -> Bool {
        guard let unit = Library.unit(of: chapter) else { return data.paid }
        return canOpen(unit)
    }

    // MARK: Learning

    func isDone(_ chapter: Chapter) -> Bool { data.done.contains(chapter.id) }

    func finish(_ chapter: Chapter) {
        let isNew = !isDone(chapter)
        if isNew { data.done.append(chapter.id) }
        earn(isNew ? 20 : 5)
    }

    /// The story picked for them in onboarding, then the path in order.
    var nextChapter: Chapter? {
        if let first = Library.chapter(data.firstChapter), !isDone(first) { return first }
        return Library.chapters.first { !isDone($0) }
    }

    func readPart(_ index: Int, of chapter: Chapter) {
        var read = data.partsRead[chapter.id] ?? []
        guard !read.contains(index) else { return }
        read.append(index)
        data.partsRead[chapter.id] = read
        earn(2)
    }

    func hasRead(_ index: Int, of chapter: Chapter) -> Bool {
        data.partsRead[chapter.id]?.contains(index) ?? false
    }

    func told(_ chapter: Chapter) {
        if !data.told.contains(chapter.id) { data.told.append(chapter.id) }
        earn(10)
    }

    func record(_ question: Question, correct: Bool) {
        if correct {
            data.toRevisit.removeAll { $0 == question.id }
        } else if !data.toRevisit.contains(question.id) {
            data.toRevisit.append(question.id)
        }
    }

    // MARK: Question of the day

    var dailyQuestion: Question {
        let day = Int(Date().timeIntervalSince1970 / 86_400)
        return Library.questions[day % Library.questions.count]
    }

    var dailyPick: Int? { data.dailyDay == today ? data.dailyPick : nil }

    func answerDaily(_ pick: Int) {
        guard dailyPick == nil else { return }
        let q = dailyQuestion
        data.dailyDay = today
        data.dailyPick = pick
        record(q, correct: pick == q.answer)
        earn(pick == q.answer ? 10 : 3)
    }

    // MARK: Leagues

    func createLeague(_ name: String) -> League {
        let letters = Array("ABCDEFGHJKMNPQRSTUVWXYZ23456789")
        let code = String((0..<6).map { _ in letters.randomElement() ?? "A" })
        let league = League(code: code, name: name)
        data.leagues.append(league)
        return league
    }

    /// Without a server there is nothing to look the code up in, so any
    /// six-character code opens a sample league.
    func joinLeague(_ code: String) -> Bool {
        let clean = code.uppercased().filter { $0.isLetter || $0.isNumber }
        guard clean.count == 6, !data.leagues.contains(where: { $0.code == clean }) else { return false }
        data.leagues.append(League(code: clean, name: "League \(clean)"))
        return true
    }

    // MARK: Reminder

    private static let reminderIDs = ["daily"] + (1...7).map { "day\($0)" }

    func setReminder(_ reminder: Reminder) {
        data.reminder = reminder
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: Self.reminderIDs)
        guard reminder.often != .never else { return }
        center.requestAuthorization(options: [.alert, .sound]) { granted, _ in
            guard granted else { return }
            let content = UNMutableNotificationContent()
            content.title = "Your story is waiting"
            content.body = "A few minutes with Suaal keeps your streak going."
            content.sound = .default
            let days: [Int?] = reminder.often == .daily ? [nil] : reminder.days.map { Optional($0) }
            for day in days {
                var when = DateComponents()
                when.hour = reminder.hour
                when.minute = reminder.minute
                when.weekday = day
                let id = day.map { "day\($0)" } ?? "daily"
                let trigger = UNCalendarNotificationTrigger(dateMatching: when, repeats: true)
                UNUserNotificationCenter.current().add(UNNotificationRequest(identifier: id, content: content, trigger: trigger))
            }
        }
    }

    func startAgain() {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: Self.reminderIDs)
        data = SaveData()
        tab = .home
    }
}
