import AVFoundation
import MediaPlayer
import SwiftUI

/// Plays a chapter's recordings one after another as if they were a single
/// track, and says which paragraph it is on. If a recording is missing, the
/// phone's best English voice reads that paragraph. Neither ever recites the
/// Qur'an or a dua in Arabic.
@Observable
final class Narrator: NSObject, AVAudioPlayerDelegate, AVSpeechSynthesizerDelegate {
    struct Line {
        let file: String
        let text: String

        init(_ para: Para) {
            file = para.audio
            text = para.text
        }
    }

    private(set) var current = 0            // the paragraph it's on
    private(set) var playing = false
    private(set) var time: Double = 0       // seconds into the whole chapter
    private(set) var total: Double = 0
    private(set) var ended = false

    var rate: Double = 1 {
        didSet {
            player?.rate = Float(rate)
            updateCard()
        }
    }

    /// Anything has been played, so there's a place to go back to.
    var started: Bool { playing || time > 0.5 }

    /// The time to show. At the end it matches the total, which is rounded.
    var shownTime: Double { ended ? total.rounded() : time }

    /// How far through the current paragraph it is, from 0 to 1.
    var part: Double {
        guard current < lengths.count, lengths[current] > 0 else { return 0 }
        return min(1, max(0, (time - starts[current]) / lengths[current]))
    }

    @ObservationIgnored private var lines: [Line] = []
    @ObservationIgnored private var lengths: [Double] = []
    @ObservationIgnored private var starts: [Double] = []
    @ObservationIgnored private var player: AVAudioPlayer?
    @ObservationIgnored private let synth = AVSpeechSynthesizer()
    @ObservationIgnored private var ticker: Timer?
    @ObservationIgnored private var watches: [NSObjectProtocol] = []
    @ObservationIgnored private var resumeAfter = false     // it was playing when a call or Siri cut in

    /// Only one story is read at a time.
    @ObservationIgnored private static weak var speaking: Narrator?

    override init() {
        super.init()
        synth.delegate = self
    }

    deinit {
        ticker?.invalidate()
        watches.forEach(NotificationCenter.default.removeObserver)
    }

    // MARK: Lengths

    @ObservationIgnored private static var known: [String: Double] = [:]

    private static func url(_ file: String) -> URL? {
        Bundle.main.url(forResource: file, withExtension: "m4a", subdirectory: "Audio")
    }

    static func length(of para: Para) -> Double { length(Line(para)) }
    static func length(of paras: [Para]) -> Double { paras.reduce(0) { $0 + length(of: $1) } }

    private static func length(_ line: Line) -> Double {
        if let found = known[line.file] { return found }
        let seconds = url(line.file).flatMap { try? AVAudioPlayer(contentsOf: $0).duration } ?? Double(line.text.count) / 14
        known[line.file] = seconds
        return seconds
    }

    // MARK: The lock screen

    /// What the lock screen shows. Without one, the audio stops when they
    /// leave the app.
    @ObservationIgnored private var card: [String: Any]?
    @ObservationIgnored private var commands: [(MPRemoteCommand, Any)] = []

    func showOnLockScreen(_ title: String, detail: String, art: String?) {
        var card: [String: Any] = [MPMediaItemPropertyTitle: title, MPMediaItemPropertyArtist: detail]
        if let image = art.flatMap({ UIImage(named: $0) }) {
            card[MPMediaItemPropertyArtwork] = MPMediaItemArtwork(boundsSize: image.size) { _ in image }
        }
        self.card = card
    }

    private func updateCard() {
        guard Self.speaking === self, var card else { return }
        card[MPMediaItemPropertyPlaybackDuration] = total
        card[MPNowPlayingInfoPropertyElapsedPlaybackTime] = time
        card[MPNowPlayingInfoPropertyPlaybackRate] = playing ? rate : 0
        MPNowPlayingInfoCenter.default().nowPlayingInfo = card
    }

    private func listenForCommands() {
        guard card != nil, commands.isEmpty else { return }
        let center = MPRemoteCommandCenter.shared()
        func on(_ command: MPRemoteCommand, _ action: @escaping (Narrator, MPRemoteCommandEvent) -> Void) {
            commands.append((command, command.addTarget { [weak self] event in
                guard let self else { return .commandFailed }
                action(self, event)
                return .success
            }))
        }
        center.skipBackwardCommand.preferredIntervals = [10]
        center.skipForwardCommand.preferredIntervals = [10]
        on(center.playCommand) { me, _ in me.play() }
        on(center.pauseCommand) { me, _ in me.pause() }
        on(center.togglePlayPauseCommand) { me, _ in me.toggle() }
        on(center.skipBackwardCommand) { me, _ in me.skip(-10) }
        on(center.skipForwardCommand) { me, _ in me.skip(10) }
        on(center.changePlaybackPositionCommand) { me, event in
            if let to = (event as? MPChangePlaybackPositionCommandEvent)?.positionTime { me.seek(to: to) }
        }
    }

    // MARK: Controls

    /// Gets a chapter ready without playing it.
    func load(_ paras: [Para], at seconds: Double = 0) {
        lines = paras.map(Line.init)
        lengths = lines.map(Self.length)
        starts = lengths.indices.map { lengths[..<$0].reduce(0, +) }
        total = lengths.reduce(0, +)
        seek(to: seconds < total - 1 ? seconds : 0)
    }

    func toggle() { if playing { pause() } else { play() } }

    func play() {
        guard !lines.isEmpty, !playing else { return }
        if ended { seek(to: 0) }
        takeOver()
        resumeAfter = false
        if let player {
            playing = player.play()
        } else {
            if synth.isPaused { synth.continueSpeaking() } else { speak(lines[current].text) }
            playing = true
        }
        if playing { tick() }
        updateCard()
    }

    func pause() {
        resumeAfter = false
        guard playing else { return }
        if let player { player.pause() } else { synth.pauseSpeaking(at: .immediate) }
        playing = false
        ticker?.invalidate()
        updateTime()
        updateCard()
    }

    /// When a paragraph begins, in seconds into the chapter.
    func beginning(of line: Int) -> Double { starts.indices.contains(line) ? starts[line] : 0 }

    func skip(_ seconds: Double) { seek(to: time + seconds) }
    func go(to line: Int) { if line < starts.count { seek(to: starts[line]) } }

    func seek(to seconds: Double) {
        guard !lines.isEmpty else { return }
        let was = playing
        halt()
        // Moving to the very end finishes it, so play starts it again.
        if seconds > 0, seconds >= total - 0.3 { return finish() }
        let target = max(0, seconds)
        current = starts.lastIndex { $0 <= target } ?? 0
        ended = false
        open(current, at: target - starts[current])
        if was { play() } else { updateCard() }
    }

    func stop() {
        halt()
        commands.forEach { $0.0.removeTarget($0.1) }
        commands = []
        watches.forEach(NotificationCenter.default.removeObserver)
        watches = []
        release()
    }

    private func halt() {
        ticker?.invalidate()
        player?.delegate = nil
        player?.stop()
        player = nil
        synth.stopSpeaking(at: .immediate)
        playing = false
        resumeAfter = false
    }

    private func open(_ index: Int, at seconds: Double) {
        current = index
        time = starts[index] + seconds
        guard let url = Self.url(lines[index].file), let sound = try? AVAudioPlayer(contentsOf: url) else { return }
        sound.delegate = self
        sound.enableRate = true
        sound.rate = Float(rate)
        sound.currentTime = seconds
        player = sound
    }

    private func next() {
        guard playing else { return }
        halt()
        if current + 1 < lines.count {
            open(current + 1, at: 0)
            play()
        } else {
            finish()
        }
    }

    private func finish() {
        current = lines.count - 1
        time = total
        ended = true
        release()
    }

    private func tick() {
        ticker?.invalidate()
        let timer = Timer(timeInterval: 0.2, repeats: true) { [weak self] _ in self?.updateTime(0.2) }
        RunLoop.main.add(timer, forMode: .common)       // keeps going while they scroll
        ticker = timer
    }

    private func updateTime(_ passed: Double = 0) {
        guard current < starts.count else { return }
        if let player {
            time = starts[current] + player.currentTime
        } else {
            time = min(time + passed, starts[current] + lengths[current])
        }
    }

    // MARK: Sharing the speaker

    private func takeOver() {
        if Self.speaking !== self { Self.speaking?.pause() }
        Self.speaking = self
        try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .spokenAudio)
        try? AVAudioSession.sharedInstance().setActive(true)
        if watches.isEmpty { watch() }
        listenForCommands()
    }

    /// Lets music or a podcast they had on carry on.
    private func release() {
        guard Self.speaking === self else { return }
        Self.speaking = nil
        if card != nil { MPNowPlayingInfoCenter.default().nowPlayingInfo = nil }
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    }

    /// Pauses for calls, Siri and headphones coming out, so
    /// the button always says what is really happening.
    private func watch() {
        let center = NotificationCenter.default
        let session = AVAudioSession.sharedInstance()
        watches = [
            center.addObserver(forName: AVAudioSession.interruptionNotification, object: session, queue: .main) { [weak self] note in
                self?.interrupted(note)
            },
            center.addObserver(forName: AVAudioSession.routeChangeNotification, object: session, queue: .main) { [weak self] note in
                let raw = note.userInfo?[AVAudioSessionRouteChangeReasonKey] as? UInt
                if raw == AVAudioSession.RouteChangeReason.oldDeviceUnavailable.rawValue { self?.pause() }
            },
            center.addObserver(forName: UIApplication.didEnterBackgroundNotification, object: nil, queue: .main) { [weak self] _ in
                if self?.card == nil { self?.pause() }
            },
        ]
    }

    private func interrupted(_ note: Notification) {
        guard let raw = note.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt,
              let type = AVAudioSession.InterruptionType(rawValue: raw) else { return }
        if type == .began {
            let was = playing
            pause()
            resumeAfter = was
        } else {
            let options = AVAudioSession.InterruptionOptions(rawValue: note.userInfo?[AVAudioSessionInterruptionOptionKey] as? UInt ?? 0)
            if resumeAfter && options.contains(.shouldResume) { play() }
            resumeAfter = false
        }
    }

    // MARK: Fallback voice

    private func speak(_ text: String) {
        let spoken = text
            .replacingOccurrences(of: "ﷺ", with: ", peace and blessings be upon him,")
            .replacingOccurrences(of: "رضي الله عنهما", with: ", may Allah be pleased with them,")
            .replacingOccurrences(of: "رضي الله عنهم", with: ", may Allah be pleased with them,")
            .replacingOccurrences(of: "رضي الله عنها", with: ", may Allah be pleased with her,")
            .replacingOccurrences(of: "رضي الله عنه", with: ", may Allah be pleased with him,")
        let utterance = AVSpeechUtterance(string: spoken)
        let english = AVSpeechSynthesisVoice.speechVoices().filter { $0.language == "en-GB" }
        utterance.voice = english.max { $0.quality.rawValue < $1.quality.rawValue } ?? AVSpeechSynthesisVoice(language: "en-GB")
        utterance.rate = AVSpeechUtteranceDefaultSpeechRate * 0.92 * Float(min(rate, 1.25))
        synth.speak(utterance)
    }

    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        DispatchQueue.main.async { [weak self] in
            guard let self, self.player === player else { return }
            self.next()
        }
    }

    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        DispatchQueue.main.async { [weak self] in self?.next() }
    }
}
