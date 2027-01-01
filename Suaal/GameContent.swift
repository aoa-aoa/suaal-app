import Foundation

// Game words. House rule: nobody acts as, imitates or draws a prophet or a
// Companion. Their names only appear in games played with spoken facts.

enum GameCategory: String, CaseIterable, Identifiable {
    case prophets, seerah, sahaba, places, everyday

    var id: String { rawValue }

    var title: String {
        switch self {
        case .prophets: return "Prophets"
        case .seerah: return "Seerah"
        case .sahaba: return "Sahaba"
        case .places: return "Places & worship"
        case .everyday: return "Everyday things"
        }
    }
}

/// Two related words. Most players get one, the imposter gets the other.
struct ImposterPair: Hashable {
    let category: GameCategory
    let a: String
    let b: String
    let link: String
    var key: String { a + "/" + b }

    init(_ category: GameCategory, _ a: String, _ b: String, _ link: String) {
        self.category = category
        self.a = a
        self.b = b
        self.link = link
    }
}

enum GameContent {
    static let pairs: [ImposterPair] = [
        ImposterPair(.sahaba, "Abu Bakr", "'Umar", "Both were caliphs, and both are among the ten promised Paradise."),
        ImposterPair(.sahaba, "'Uthman", "'Ali", "Both were caliphs, and both married daughters of the Prophet ﷺ."),
        ImposterPair(.sahaba, "Talhah", "az-Zubayr", "Both are among the ten promised Paradise."),
        ImposterPair(.sahaba, "Khadijah", "'A'ishah", "Both are Mothers of the Believers."),
        ImposterPair(.sahaba, "Khalid ibn al-Walid", "Abu 'Ubaydah", "Both led Muslim armies."),
        ImposterPair(.sahaba, "Sa'd ibn Mu'adh", "Anas ibn an-Nadr", "Both were from the Ansar, and they met at Uhud."),
        ImposterPair(.sahaba, "Bilal", "Mus'ab ibn 'Umayr", "Both were early Muslims in Makkah who made the Hijrah and were at Badr."),
        ImposterPair(.prophets, "Musa", "Harun", "They were brothers, sent together to Pharaoh."),
        ImposterPair(.prophets, "Ibrahim", "Isma'il", "Father and son, who raised the foundations of the Kaaba."),
        ImposterPair(.prophets, "Dawud", "Sulayman", "Father and son, and both were given a kingdom."),
        ImposterPair(.prophets, "Zakariyya", "Yahya", "Father and son."),
        ImposterPair(.prophets, "Nuh", "Yunus", "Both have a story with a ship."),
        ImposterPair(.prophets, "Yusuf", "Ya'qub", "Father and son, separated for years."),
        ImposterPair(.prophets, "Hud", "Salih", "Hud was sent to 'Ad, and Salih to Thamud."),
        ImposterPair(.seerah, "Badr", "Uhud", "The first two major battles."),
        ImposterPair(.seerah, "Cave of Hira'", "Cave of Thawr", "One is where revelation began, the other a hiding place on the Hijrah."),
        ImposterPair(.seerah, "The Hijrah to Madinah", "The migration to Abyssinia", "Both were journeys to escape persecution."),
        ImposterPair(.seerah, "The Trench", "Khaybar", "Two major events of the Madinan years."),
        ImposterPair(.places, "Makkah", "Madinah", "The two sacred cities."),
        ImposterPair(.places, "Safa", "Marwah", "The two hills pilgrims walk between."),
        ImposterPair(.places, "Hajj", "'Umrah", "Both are visits to the Kaaba in worship."),
        ImposterPair(.places, "Fajr", "Maghrib", "Prayers at either end of the daylight."),
        ImposterPair(.places, "Eid al-Fitr", "Eid al-Adha", "The two Eids."),
        ImposterPair(.places, "Suhoor", "Iftar", "The meals on either side of a fast."),
        ImposterPair(.everyday, "Camel", "Horse", "Both are animals people ride."),
        ImposterPair(.everyday, "Samosa", "Spring roll", "Both are fried, folded and full of filling."),
        ImposterPair(.everyday, "Tea", "Coffee", "Both are hot drinks."),
        ImposterPair(.everyday, "Beach", "Desert", "Both are full of sand."),
        ImposterPair(.everyday, "Moon", "Sun", "Both are in the sky, and both light the earth."),
        ImposterPair(.everyday, "Bus", "Train", "Both carry lots of people at once."),
        ImposterPair(.everyday, "Pillow", "Blanket", "Both are on a bed."),
        ImposterPair(.everyday, "Umbrella", "Raincoat", "Both keep the rain off."),
        ImposterPair(.everyday, "Library", "Bookshop", "Both are full of books."),
        ImposterPair(.everyday, "Biryani", "Pilau", "Both are rice dishes with spices."),
        ImposterPair(.everyday, "Football", "Basketball", "Both are team games with a ball."),
        ImposterPair(.everyday, "Lemon", "Lime", "Both are sour fruit."),
        ImposterPair(.everyday, "Honey", "Date syrup", "Both are sweet and sticky."),
        ImposterPair(.everyday, "Mountain", "Volcano", "Both are very high."),
        ImposterPair(.everyday, "Doctor", "Dentist", "Both look after your health."),
        ImposterPair(.everyday, "Lion", "Tiger", "Both are big cats."),
        ImposterPair(.everyday, "Aeroplane", "Helicopter", "Both fly."),
        ImposterPair(.everyday, "Snow", "Rain", "Both fall from the clouds."),
        ImposterPair(.everyday, "Kitchen", "Restaurant", "Both are where food is cooked."),
        ImposterPair(.everyday, "Ladder", "Stairs", "Both take you up."),
    ]

    static let headsUp: [GameCategory: [String]] = [
        .prophets: ["Nuh", "Ibrahim", "Musa", "'Isa", "Yunus", "Yusuf", "Sulayman", "Dawud", "Adam", "Ayyub", "Harun", "Isma'il", "Ya'qub", "Zakariyya", "Yahya", "Salih"],
        .seerah: ["Cave of Hira'", "The Hijrah", "Badr", "Uhud", "The Trench", "Khaybar", "Abyssinia", "Hudaybiyyah", "The conquest of Makkah", "Cave of Thawr", "The Farewell Hajj", "al-Isra'"],
        .sahaba: ["Abu Bakr", "'Umar", "'Uthman", "'Ali", "Khadijah", "'A'ishah", "Bilal", "Khalid ibn al-Walid", "Mus'ab ibn 'Umayr", "Talhah", "az-Zubayr", "Abu 'Ubaydah", "Salman", "Anas ibn an-Nadr"],
        .places: ["Zamzam", "The Kaaba", "Iftar", "Suhoor", "Wudu", "Eid", "Zakah", "Tawaf", "Minaret", "Miswak", "Dates", "Prayer mat", "Adhan", "Arafah"],
        .everyday: ["Camel", "Samosa", "Umbrella", "Volcano", "Helicopter", "Penguin", "Toothbrush", "Trampoline", "Pizza", "Lion", "Rainbow", "Astronaut", "Library", "Popcorn", "Football", "Dentist", "Elephant", "Sunglasses", "Ice cream", "Bicycle", "Butterfly", "Teapot", "Lighthouse", "Spaghetti", "Wheelbarrow"],
    ]

    static let act: [String] = [
        "Eating suhoor half asleep", "Looking for the new moon", "Giving out Eid gifts", "Digging a trench",
        "Drinking Zamzam", "Packing for Hajj", "Making wudu", "Using a miswak",
        "Ironing Eid clothes", "Cooking for iftar", "Building a mosque", "Planting a palm tree",
        "Feeding a hungry cat", "Carrying water in the desert", "Pitching a tent", "Finding your shoes after Jumu'ah",
        "Putting money in the sadaqah box",
        "Folding a prayer mat", "Stirring a big pot of soup", "Pouring tea for guests", "Riding a camel",
        "Baking bread", "Watering the plants", "Wrapping a present", "Blowing up balloons for Eid",
        "Taking a family photo at Eid", "Sweeping the floor", "Watching the clock before iftar", "Putting up lanterns",
        "Helping a neighbour move house", "Pulling a bucket up from a well", "Walking through a sandstorm", "Rowing a boat",
        "Climbing a mountain", "Getting a stone out of your shoe", "Trying not to wake the baby", "Squeezing into a full car",
        "Carrying too much shopping", "Choosing sweets in a shop", "Eating something far too hot", "Lighting a campfire",
    ]

    static let draw: [String] = [
        "The Ark", "A great fish", "The Kaaba", "A crescent moon", "A palm tree", "A minaret", "A lantern",
        "An elephant", "A well", "A cave in a mountain", "A shepherd's staff", "Dates on a plate",
        "A prayer mat", "A tent", "A sea split in two", "A gourd plant", "The seven fat cows",
        "A camel", "A market stall", "A sand dune", "An oasis", "A bridge", "A campfire", "A water jug", "A teapot",
        "A samosa", "A gift box", "A rainbow", "A bee", "An ant", "A key", "An open book", "A city gate",
        "A bowl of soup", "A suitcase", "A sheep", "A donkey", "A bird's nest", "A bunch of grapes", "A shooting star", "A lighthouse",
    ]

    // MARK: Guess Who

    struct Person: Identifiable, Hashable {
        let id: String
        let facts: Set<String>
        let about: String
    }

    static let clues: [(id: String, ask: String)] = [
        ("woman", "Is this a woman?"),
        ("ten", "One of the ten promised Paradise?"),
        ("caliph", "Was this person a caliph?"),
        ("ansar", "From the Ansar of Madinah?"),
        ("badr", "Took part at Badr?"),
        ("martyr", "Died a martyr?"),
        ("daughter", "Married a daughter of the Prophet ﷺ?"),
        ("adhan", "Known for calling the adhan?"),
        ("hadith", "Narrated over a thousand hadith?"),
        ("sword", "Called a sword of Allah?"),
        ("child", "A child of the Prophet ﷺ?"),
    ]

    static let people: [Person] = [
        Person(id: "Abu Bakr", facts: ["ten", "caliph", "badr"], about: "The Prophet's ﷺ companion in the cave, and the first caliph."),
        Person(id: "'Umar", facts: ["ten", "caliph", "badr", "martyr"], about: "The second caliph."),
        Person(id: "'Uthman", facts: ["ten", "caliph", "martyr", "daughter"], about: "The third caliph, known for his modesty."),
        Person(id: "'Ali", facts: ["ten", "caliph", "badr", "martyr", "daughter"], about: "The fourth caliph, given the banner at Khaybar."),
        Person(id: "Talhah", facts: ["ten", "martyr"], about: "He shielded the Prophet ﷺ with his hand at Uhud."),
        Person(id: "az-Zubayr", facts: ["ten", "badr", "martyr"], about: "The disciple of the Prophet ﷺ."),
        Person(id: "Abu 'Ubaydah", facts: ["ten", "badr"], about: "The trustworthy one of this ummah."),
        Person(id: "Khadijah", facts: ["woman"], about: "The first wife of the Prophet ﷺ, who comforted him after the first revelation."),
        Person(id: "'A'ishah", facts: ["woman", "hadith"], about: "Mother of the Believers, and one of the greatest narrators of hadith."),
        Person(id: "Bilal", facts: ["badr", "adhan"], about: "The caller to prayer."),
        Person(id: "Sa'd ibn Mu'adh", facts: ["ansar", "badr", "martyr"], about: "A leader of the Ansar."),
        Person(id: "Mus'ab ibn 'Umayr", facts: ["badr", "martyr"], about: "Sent to teach the people of Madinah before the Hijrah."),
        Person(id: "Fatimah", facts: ["woman", "child"], about: "The daughter of the Prophet ﷺ, who called her a part of him."),
        Person(id: "Khalid", facts: ["sword"], about: "Called a sword from the swords of Allah (Bukhari 3757)."),
    ]
}
