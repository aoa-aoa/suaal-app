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

    override init() {
        super.init()
        synth.delegate = self
    }

    var playing: Bool { current != nil && !paused }

    func toggle(_ newLines: [Line]) {
        if current == nil {
            lines = newLines
            try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .spokenAudio)
            try? AVAudioSession.sharedInstance().setActive(true)
            play(0)
        } else if paused {
            if let player { player.play() } else { synth.continueSpeaking() }
            paused = false
        } else {
            if let player { player.pause() } else { synth.pauseSpeaking(at: .word) }
            paused = true
        }
    }

    func stop() {
        player?.stop()
        player = nil
        synth.stopSpeaking(at: .immediate)
        lines = []
        current = nil
        paused = false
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
            sound.play()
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
