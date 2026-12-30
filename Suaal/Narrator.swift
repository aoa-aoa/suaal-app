import AVFoundation
import SwiftUI

/// Plays a chapter's recordings one paragraph at a time and says which one it
/// is on. If a recording is missing, the phone's best English voice reads that
/// paragraph. Neither ever recites the Qur'an or a dua in Arabic.
@Observable
final class Narrator: NSObject, AVAudioPlayerDelegate, AVSpeechSynthesizerDelegate {
    struct Line {
        let file: String
        let text: String
    }

    var current: Int?
    var paused = false

    @ObservationIgnored private var lines: [Line] = []
    @ObservationIgnored private var player: AVAudioPlayer?
    @ObservationIgnored private let synth = AVSpeechSynthesizer()

    @ObservationIgnored private var watches: [NSObjectProtocol] = []
    @ObservationIgnored private var resumeAfter = false     // it was playing when a call or Siri cut in

    /// Only one story is read at a time.
    @ObservationIgnored private static weak var speaking: Narrator?

    override init() {
        super.init()
        synth.delegate = self
    }

    deinit { watches.forEach(NotificationCenter.default.removeObserver) }

    var playing: Bool { current != nil && !paused }

    func toggle(_ newLines: [Line]) {
        if current == nil {
            lines = newLines
            takeOver()
            play(0)
        } else if paused {
            resume()
        } else {
            pause()
        }
    }

    func stop() {
        player?.stop()
        player = nil
        synth.stopSpeaking(at: .immediate)
        lines = []
        current = nil
        paused = false
        resumeAfter = false
        watches.forEach(NotificationCenter.default.removeObserver)
        watches = []
        if Self.speaking === self {
            Self.speaking = nil
            // Lets music or a podcast they had on carry on.
            try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
        }
    }

    private func pause() {
        guard playing else { return }
        if let player { player.pause() } else { synth.pauseSpeaking(at: .immediate) }
        paused = true
        resumeAfter = false
    }

    private func resume() {
        guard current != nil, paused else { return }
        takeOver()
        if let player {
            paused = !player.play()
        } else {
            synth.continueSpeaking()
            paused = false
        }
        resumeAfter = false
    }

    private func takeOver() {
        if Self.speaking !== self { Self.speaking?.pause() }
        Self.speaking = self
        try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .spokenAudio)
        try? AVAudioSession.sharedInstance().setActive(true)
        if watches.isEmpty { watch() }
    }

    // MARK: Interruptions

    /// Pauses for calls, Siri, headphones coming out and leaving the app, so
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
                self?.pause()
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
            if resumeAfter && options.contains(.shouldResume) { resume() }
            resumeAfter = false
        }
    }

    private func play(_ index: Int) {
        guard index < lines.count else { return stop() }
        current = index
        paused = false
        player = nil
        let line = lines[index]
        if let url = Bundle.main.url(forResource: line.file, withExtension: "m4a", subdirectory: "Audio"),
           let sound = try? AVAudioPlayer(contentsOf: url) {
            sound.delegate = self
            player = sound
            paused = !sound.play()
        } else {
            speak(line.text)
        }
    }

    private func next() {
        guard let current else { return }
        play(current + 1)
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
        utterance.rate = AVSpeechUtteranceDefaultSpeechRate * 0.92
        synth.speak(utterance)
    }

    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        DispatchQueue.main.async { [weak self] in self?.next() }
    }

    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        DispatchQueue.main.async { [weak self] in self?.next() }
    }
}
