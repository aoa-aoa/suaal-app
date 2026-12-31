# Suaal app (SwiftUI)

Native SwiftUI, iOS 17+. No packages, no account and no server. It installs as "Suaal", next to the first two mock-ups.

## Open it

1. Unzip, then double-click `Suaal.xcodeproj`.
2. Pick an iPhone simulator at the top of Xcode.
3. Press Run (Cmd + R).

To see both versions: "Get all of Suaal" on the offer page opens everything without charging. Settings has a button that goes back to the free version.

## Free and full

Free has Unit 1, the question of the day and a reminder. Everything else can be seen but is locked. The rules are in one place, under "Free and full" in `Store.swift`. Prices are placeholders in `PaywallView.swift`.

## What is only a demo

- Nothing is charged. Real payments need StoreKit and products set up in App Store Connect.
- Other players on the leaderboards and in leagues are samples. Any six-character code opens a sample league.
- Online Battle plays a computer opponent.

## Sources

- Every Bukhari, Muslim, Tirmidhi, Abu Dawud and Ibn Majah number was looked up in an English hadith collection (fawazahmed0/hadith-api). Qur'an references were matched to the text.
- References to books without numbers (al-Raheeq al-Makhtum, al-Bidaya wan-Nihaya, Siyar A'lam al-Nubala, the tafsirs) and Musnad Ahmad still need checking against the books.
- No scholar has reviewed the stories, lessons or questions yet.

- The passage matched to each question in `passages.json` was checked by reading, not by a scholar.

## The design

Every story is a window. Reading a chapter lights a small one, and finishing the story lights the large one. Nothing in the app draws a person. Ten stories have paintings (`Assets.xcassets/art-*`); the other 22 have patterned glass in their own colours. To add a painting, add `art-<story id>` and its id to `Painting.exists` in `Window.swift`.

Titles are Rakkas (its line spacing was tightened), Arabic is Amiri, reading is New York and everything else is San Francisco. Rakkas and Amiri are under the SIL Open Font Licence.

## Editing

- `stories.json`: the 32 stories, short and full
- `questions.json`: the 320 questions, ten for each story
- `Content.swift`: the units, the moods and the words to know
- `passages.json`: which paragraph answers each question, by its recording. Used to replay the exact passage. Four questions have no entry because their story never gives the answer, so they are only asked in the daily question and Online Battle.
- `Window.swift`: the windows, the paintings, the patterned glass, and each story's two colours
- `ReaderView.swift`, `ChapterView.swift`, `QuestionViews.swift`: a story from first page to lit window
- `GameParts.swift`: the screen, chips, clock and large words every game is built from
- `GameFilms.swift`: the films that show how each game is played, drawn from the same flat pieces
- `Theme.swift`: shared colours, fonts and spacing
- `Audio/`: one recording per paragraph, such as `nuh_0.m4a`. If you change a paragraph, delete its recording and the phone's voice reads the new words.
- `generate_project.py`: run after adding or removing a Swift, font or JSON file

Narration was made with the open-source Kokoro voice model (Apache 2.0 licence).
