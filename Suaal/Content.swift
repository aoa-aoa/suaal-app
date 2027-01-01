import Foundation

// The learning path. The words themselves are in stories.json and
// questions.json, so they can be edited without touching any code.
// Nothing here has been approved by a scholar yet.

struct Para: Codable, Hashable {
    let text: String
    let source: String
    let audio: String       // its recording in the Audio folder
}

/// One chapter of a full story.
struct StoryPart: Codable, Hashable {
    let title: String
    let paras: [Para]
}

struct Dua: Codable, Hashable {
    let arabic: String
    let meaning: String
    let source: String
}

struct Lesson: Codable, Hashable {
    let text: String
    let source: String?     // nil means a team reflection, shown as such
}

struct Chapter: Codable, Identifiable, Hashable {
    let id: String
    let title: String
    let honorific: String
    let subtitle: String
    let icon: String
    let short: [Para]
    let parts: [StoryPart]
    let dua: Dua?
    let lessons: [Lesson]
}

struct LearnUnit: Identifiable {
    let id: String
    let label: String
    let title: String
    let detail: String
    let icon: String
    let chapters: [Chapter]
}

struct Question: Codable, Identifiable, Hashable {
    let id: String
    let chapter: String
    let stars: Int
    let text: String
    let options: [String]
    let answer: Int
    let why: String
    let source: String

    let about: String?      // whose story it's from, or nil if that gives the answer away

    var category: String {
        let unit = Library.units.first { unit in unit.chapters.contains { $0.id == chapter } }
        return (about ?? unit?.title ?? "Suaal").uppercased()
    }

    /// The same question with its answers in another order.
    func mixed() -> Question {
        let order = Array(options.indices).shuffled()
        return Question(
            id: id, chapter: chapter, stars: stars, text: text, options: order.map { options[$0] },
            answer: order.firstIndex(of: answer) ?? answer, why: why, source: source, about: about
        )
    }
}

/// Something a person might need today, and the stories that speak to it.
struct Mood: Identifiable, Hashable {
    let id: String
    let title: String
    let icon: String
    let stories: [MoodStory]
}

struct MoodStory: Hashable {
    let chapter: String
    let because: String
}

enum Library {
    private static let stories: [Chapter] = load("stories")
    static let questions: [Question] = load("questions")

    /// The paragraph that tells you the answer to each question, by its
    /// recording. Every pair was read and matched by hand. A question that
    /// isn't here is one the story never answers, so the story doesn't ask it.
    static let passages: [String: String] = load("passages")

    /// Both files are inside the app, so a failure here means one was left out
    /// of the project or has a typing mistake in it.
    private static func load<T: Decodable>(_ name: String) -> T {
        guard let url = Bundle.main.url(forResource: name, withExtension: "json") else {
            fatalError("\(name).json is missing from the app")
        }
        do {
            return try JSONDecoder().decode(T.self, from: Data(contentsOf: url))
        } catch {
            fatalError("\(name).json could not be read: \(error)")
        }
    }

    private static func pick(_ ids: [String]) -> [Chapter] {
        ids.compactMap { id in stories.first { $0.id == id } }
    }

    static let units: [LearnUnit] = [
        LearnUnit(id: "prophets", label: "UNIT 1", title: "Five Prophets", detail: "The five of strong resolve", icon: "sparkles", chapters: pick(["nuh", "ibrahim", "musa", "isa", "revelation"])),
        LearnUnit(id: "seerah", label: "UNIT 2", title: "The Seerah", detail: "The Hijrah, Badr and the Trench", icon: "moon.stars.fill", chapters: pick(["hijrah", "badr", "trench"])),
        LearnUnit(id: "ten", label: "UNIT 3", title: "Ten Promised Jannah", detail: "Named together in one hadith", icon: "star.fill", chapters: pick(["abubakr", "umar", "uthman", "ali", "talhah", "zubayr", "abdurrahman", "sad", "said", "abuubaydah"])),
        LearnUnit(id: "stories", label: "UNIT 4", title: "More Stories", detail: "Prophets and Companions", icon: "book.fill", chapters: pick(["yunus", "anas", "bilal", "khadijah"])),
        LearnUnit(id: "kings", label: "UNIT 5", title: "Fathers and Sons", detail: "Adam, Yusuf and Sulayman", icon: "crown.fill", chapters: pick(["adam", "yusuf", "sulayman"])),
        LearnUnit(id: "loved", label: "UNIT 6", title: "Close to Him ﷺ", detail: "Family and Companions he loved", icon: "heart.fill", chapters: pick(["aisha", "fatimah", "musab", "sadmuadh"])),
        LearnUnit(id: "belief", label: "UNIT 7", title: "What We Believe", detail: "The foundations, from the Qur'an and Sunnah", icon: "sun.max.fill", chapters: pick(["tawhid", "jibrilhadith", "sunnah"])),
    ]

    static let chapters: [Chapter] = units.flatMap(\.chapters)

    /// Every question once, for the question of the day. Takes one story from
    /// each unit in turn, so the same story never comes up two days running.
    static let dailyOrder: [Question] = {
        let longest = units.map(\.chapters.count).max() ?? 0
        let mixed = (0..<longest).flatMap { i in units.compactMap { i < $0.chapters.count ? $0.chapters[i] : nil } }
        let sets = mixed.map { questions(for: $0) }
        let most = sets.map(\.count).max() ?? 0
        return (0..<most).flatMap { i in sets.compactMap { i < $0.count ? $0[i] : nil } }
    }()

    static func chapter(_ id: String) -> Chapter? { stories.first { $0.id == id } }
    static func unit(of chapter: Chapter) -> LearnUnit? { units.first { unit in unit.chapters.contains { $0.id == chapter.id } } }
    static func questions(for chapter: Chapter) -> [Question] { questions.filter { $0.chapter == chapter.id } }

    /// The questions these paragraphs answer.
    static func questions(for chapter: Chapter, from paras: [Para]) -> [Question] {
        let told = Set(paras.map(\.audio))
        return questions(for: chapter).filter { passages[$0.id].map(told.contains) ?? false }
    }

    static func question(_ id: String) -> Question? { questions.first { $0.id == id } }

    // MARK: What do you need today?

    /// The first four are also used in onboarding, which offers the ones that
    /// are free, in this order.
    static let moods: [Mood] = [
        Mood(id: "patience", title: "Patience", icon: "hourglass", stories: [
            MoodStory(chapter: "nuh", because: "He called his people for 950 years, and he never gave up."),
            MoodStory(chapter: "said", because: "His father spent his life searching for the truth, and the answer came through his son."),
            MoodStory(chapter: "yusuf", because: "The well, the sale and the prison all came before the dream did."),
            MoodStory(chapter: "bilal", because: "He was hurt for what he believed, and he would not take it back."),
        ]),
        Mood(id: "courage", title: "Courage", icon: "shield.fill", stories: [
            MoodStory(chapter: "musa", because: "With the sea in front of him and an army behind, he knew that his Lord would guide him."),
            MoodStory(chapter: "zubayr", because: "When a volunteer was needed, he stepped forward, again and again."),
            MoodStory(chapter: "anas", because: "He made a promise to Allah, and kept it when it was hardest."),
            MoodStory(chapter: "ali", because: "He was trusted with the banner on the day everyone hoped for it."),
        ]),
        Mood(id: "hope", title: "Hope", icon: "sunrise.fill", stories: [
            MoodStory(chapter: "yunus", because: "He called out to Allah from the darkest place there is, and he was answered."),
            MoodStory(chapter: "hijrah", because: "Two men hid in a cave with their enemies above them, and were told not to grieve."),
            MoodStory(chapter: "ibrahim", because: "He was thrown into a fire, and Allah made it cool."),
        ]),
        Mood(id: "kindness", title: "Kindness", icon: "heart.fill", stories: [
            MoodStory(chapter: "khadijah", because: "She knew just what to say when someone she loved was afraid."),
            MoodStory(chapter: "abdurrahman", because: "It has one of the most generous offers you'll ever read about, and a beautiful reply."),
            MoodStory(chapter: "uthman", because: "He gave so much, and he was known for his modesty."),
        ]),
        Mood(id: "gratitude", title: "Gratitude", icon: "hands.sparkles.fill", stories: [
            MoodStory(chapter: "sulayman", because: "He was given a kingdom like no other, and he asked for help to be thankful."),
            MoodStory(chapter: "nuh", because: "Allah called him a grateful servant."),
        ]),
        Mood(id: "forgiveness", title: "Forgiveness", icon: "arrow.uturn.backward.circle.fill", stories: [
            MoodStory(chapter: "adam", because: "He slipped, he turned back to his Lord, and he was forgiven."),
            MoodStory(chapter: "yusuf", because: "His brothers stood in front of him with nothing to say, and he let it go."),
        ]),
    ]

    // MARK: Words to know

    static let glossary: [(word: String, meaning: String)] = [
        ("Ansar", "The Muslims of Madinah who welcomed and supported the Muhajirun."),
        ("Ayah", "A verse of the Qur'an. It also means a sign."),
        ("Badri", "A Companion who took part in the Battle of Badr."),
        ("Caliph", "A leader of the Muslims after the Prophet ﷺ."),
        ("Dua", "Calling on Allah and asking Him."),
        ("Hadith", "A report of what the Prophet ﷺ said, did or approved of."),
        ("Hijrah", "The journey from Makkah to Madinah."),
        ("Ihsan", "To worship Allah as though you see Him, and to know that He sees you."),
        ("Iman", "Faith: held in the heart, spoken with the tongue and shown in actions."),
        ("Jannah", "Paradise."),
        ("Muhajirun", "The Muslims who left Makkah for Madinah for the sake of Allah."),
        ("Sadaqah", "Charity given for the sake of Allah."),
        ("Sahabi (plural: Sahaba)", "A Companion: someone who met the Prophet ﷺ, believed in him and died as a Muslim."),
        ("Seerah", "The life story of the Prophet ﷺ."),
        ("Shirk", "Giving to anyone else what belongs to Allah alone, such as worship."),
        ("Sunnah", "The way of the Prophet ﷺ."),
        ("Surah", "A chapter of the Qur'an. There are 114."),
        ("Taqwa", "Being mindful of Allah, by doing what He commands and leaving what He forbids."),
        ("Tawhid", "Worshipping Allah alone, with no partner."),
        ("Ummah", "The community of Muslims."),
        ("Wahy", "Revelation sent by Allah to His prophets."),
    ]
}
