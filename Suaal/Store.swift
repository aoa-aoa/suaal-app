import SwiftUI
import UIKit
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
    var theme = ""
    var depth = 1                       // 0 short, 1 full, 2 full with every source open
    var firstChapter = ""
    var reminder = Reminder()
    var paid = false                    // the full version
    var sawOffer = false                // the offer at the end of onboarding
    var partsRead: [String: [Int]] = [:]
    var told: [String] = []             // stories they have told someone
    var done: [String] = []             // finished chapter ids
    var points = 0
    var dailyDay = ""
    var dailyPick: Int? = nil
    var toRevisit: [String] = []        // question ids answered wrong
    var leagues: [League] = []
    var rulesSeen: [String] = []        // games that have shown the house rule

    // Added later, so these are optional: progress saved before they existed
    // has to keep opening.
    var dailyID: String? = nil          // the question `dailyPick` answers
    var wordsUsed: [String]? = nil      // charades words already played
    var lastStory: String? = nil        // the story they were last in
    var places: [String: Place]? = nil  // where they stopped in each story
    var darkPage: Bool? = nil           // reading in the dark
    var textStep: Int? = nil            // reading size, 0 is normal
    var speed: Double? = nil            // how fast the voice reads
    var gotBack: [String: String]? = nil    // missed questions since answered right, and the day
    var familyStories: [String]? = nil  // stories heard on a Family Night, the latest last
    var players: [String]? = nil        // who played Imposter last
    var myWords: [String]? = nil        // their own words for Heads Up
}

/// Where they stopped in a story.
struct Place: Codable, Hashable {
    let part: Int
    let seconds: Double
    let short: Bool
}

enum AppTab: Hashable { case home, stories, together }

@Observable
final class Store {
    var data = SaveData() { didSet { persist() } }
    var tab: AppTab = .home

    /// Goes up when the date changes, so an open screen moves on to the new day.
    private var dayTick = 0
    @ObservationIgnored private var dayWatch: NSObjectProtocol?

    private static let saveKey = "suaal.mockup3.v1"

    init() {
        if let raw = UserDefaults.standard.data(forKey: Self.saveKey) {
            if let saved = try? JSONDecoder().decode(SaveData.self, from: raw) {
                data = saved
            } else {
                // Kept, so progress we can't read isn't written over.
                UserDefaults.standard.set(raw, forKey: Self.saveKey + ".unread")
            }
        }
        dayWatch = NotificationCenter.default.addObserver(forName: UIApplication.significantTimeChangeNotification, object: nil, queue: .main) { [weak self] _ in
            self?.dayTick += 1
        }
    }

    private func persist() {
        if let raw = try? JSONEncoder().encode(data) {
            UserDefaults.standard.set(raw, forKey: Self.saveKey)
        }
    }

    // MARK: Days and points

    static func dayKey(_ date: Date = Date()) -> String {
        let f = DateFormatter()
        f.calendar = Calendar(identifier: .gregorian)
        f.locale = Locale(identifier: "en_US_POSIX")
        f.dateFormat = "yyyy-MM-dd"
        return f.string(from: date)
    }

    var today: String {
        _ = dayTick
        return Self.dayKey()
    }

    func earn(_ points: Int) { data.points += points }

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

    /// The story picked for them in onboarding, then the path in order. A
    /// locked story only comes up once every story they can open is finished.
    var nextChapter: Chapter? {
        if let first = Library.chapter(data.firstChapter), !isDone(first), canOpen(first) { return first }
        let left = Library.chapters.filter { !isDone($0) }
        return left.first { canOpen($0) } ?? left.first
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

    // MARK: Reading

    /// They picked the short version of each story.
    var isShort: Bool { data.depth == 0 }

    /// The chapters they'll read. The short version is a single one.
    func parts(of chapter: Chapter) -> [StoryPart] {
        isShort ? [StoryPart(title: chapter.subtitle, paras: chapter.short)] : chapter.parts
    }

    func isRead(_ index: Int, of chapter: Chapter) -> Bool {
        isShort ? isDone(chapter) : hasRead(index, of: chapter)
    }

    /// Finished in the version they're reading. Someone who lit a window with
    /// the short version can still be part way through the full story.
    func isComplete(_ chapter: Chapter) -> Bool {
        isDone(chapter) && (isShort || chapter.parts.indices.allSatisfy { hasRead($0, of: chapter) })
    }

    /// The story on Home: the one they're in the middle of, or the next one.
    var homeStory: Chapter {
        if let last = data.lastStory.flatMap(Library.chapter), canOpen(last), !isDone(last) || (!isComplete(last) && place(in: last) != nil) { return last }
        return nextChapter ?? Library.chapters[0]
    }

    /// Every chapter is read, but they left before lighting the window.
    func isReadyToLight(_ chapter: Chapter) -> Bool {
        !isShort && !isDone(chapter) && chapter.parts.indices.allSatisfy { hasRead($0, of: chapter) }
    }

    /// The chapter to open next, or the first again once they've all been read.
    func nextPart(of chapter: Chapter) -> Int {
        let parts = parts(of: chapter)
        if let place = place(in: chapter), !isRead(place.part, of: chapter) { return place.part }
        return parts.indices.first { !isRead($0, of: chapter) } ?? 0
    }

    /// Each version has its own place, so changing version loses neither.
    private func placeKey(_ chapter: Chapter) -> String { isShort ? chapter.id + "#short" : chapter.id }

    func place(in chapter: Chapter) -> Place? {
        guard let place = data.places?[placeKey(chapter)] ?? data.places?[chapter.id], place.short == isShort, parts(of: chapter).indices.contains(place.part) else { return nil }
        return place
    }

    func stopped(in chapter: Chapter, part: Int, at seconds: Double) {
        var d = data
        d.lastStory = chapter.id
        d.places = (d.places ?? [:]).merging([placeKey(chapter): Place(part: part, seconds: seconds, short: isShort)]) { $1 }
        data = d
    }

    /// Marks a chapter read. True when that was the last one left.
    func finished(_ index: Int, of chapter: Chapter) -> Bool {
        if !isShort { readPart(index, of: chapter) }
        data.places?[placeKey(chapter)] = nil
        if data.places?[chapter.id]?.short == isShort { data.places?[chapter.id] = nil }
        return isShort || chapter.parts.indices.allSatisfy { hasRead($0, of: chapter) }
    }

    func told(_ chapter: Chapter) {
        guard !data.told.contains(chapter.id) else { return }
        data.told.append(chapter.id)
        earn(10)
    }

    /// A missed question goes once it's been answered right on two different
    /// days, so it's remembered and not just repeated.
    func record(_ question: Question, correct: Bool) {
        var d = data
        var gotBack = d.gotBack ?? [:]
        if !correct {
            if !d.toRevisit.contains(question.id) { d.toRevisit.append(question.id) }
            gotBack[question.id] = nil
        } else if d.toRevisit.contains(question.id) {
            if let day = gotBack[question.id], day != today {
                d.toRevisit.removeAll { $0 == question.id }
                gotBack[question.id] = nil
            } else {
                gotBack[question.id] = today
            }
        }
        d.gotBack = gotBack
        data = d
    }

    /// The missed questions to ask today.
    var toGoOver: [Question] {
        data.toRevisit.filter { data.gotBack?[$0] != today }.compactMap(Library.question)
    }

    // MARK: Family Night

    /// The next story in the path they haven't heard together. Once they've
    /// heard them all, the one from longest ago.
    var familyStory: Chapter {
        let heard = data.familyStories ?? []
        let open = Library.chapters.filter(canOpen)
        return open.first { !heard.contains($0.id) } ?? heard.compactMap(Library.chapter).first(where: canOpen) ?? Library.chapters[0]
    }

    func heardTogether(_ chapter: Chapter) {
        data.familyStories = (data.familyStories ?? []).filter { $0 != chapter.id } + [chapter.id]
    }

    // MARK: Question of the day

    var dailyQuestion: Question {
        _ = dayTick
        let order = Library.dailyOrder
        return order[Self.dayNumber() % order.count]
    }

    /// Whole days since 1 January 2001 on the phone's own calendar, so it goes
    /// up at local midnight.
    static func dayNumber(_ date: Date = Date(), calendar: Calendar = .current) -> Int {
        var days = Calendar(identifier: .gregorian)
        days.timeZone = calendar.timeZone
        guard let first = days.date(from: DateComponents(year: 2001, month: 1, day: 1)) else { return 0 }
        return max(0, days.dateComponents([.day], from: first, to: days.startOfDay(for: date)).day ?? 0)
    }

    var dailyPick: Int? {
        data.dailyDay == today && data.dailyID == dailyQuestion.id ? data.dailyPick : nil
    }

    func answerDaily(_ pick: Int, to q: Question) {
        guard dailyPick == nil else { return }
        data.dailyDay = today
        data.dailyID = q.id
        data.dailyPick = pick
        record(q, correct: pick == q.answer)
        earn(pick == q.answer ? 10 : 3)
    }

    // MARK: Game words

    /// The words in a random order, with any not played yet first.
    func wordDeck(_ words: [String]) -> [String] {
        let used = Set(data.wordsUsed ?? [])
        return words.filter { !used.contains($0) }.shuffled() + words.filter { used.contains($0) }.shuffled()
    }

    /// Remembers a word that's been shown. Once a whole list has been played,
    /// all of it can come up again.
    func played(_ word: String, from words: [String]) {
        var used = data.wordsUsed ?? []
        if !used.contains(word) { used.append(word) }
        if words.allSatisfy(used.contains) { used.removeAll(where: words.contains) }
        data.wordsUsed = used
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
            content.title = "A story when you’re ready"
            content.body = "A few minutes with Suaal."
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
