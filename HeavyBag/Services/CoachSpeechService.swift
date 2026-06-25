import AVFoundation
import Combine
import Foundation

enum CoachSpeechSettings {
    static let voiceIdentifierKey = "coachVoiceIdentifier"
    static let speechRateKey = "coachSpeechRate"
    static let speechPitchKey = "coachSpeechPitch"
    static let speechVolumeKey = "coachSpeechVolume"

    static let defaultRate = Double(AVSpeechUtteranceDefaultSpeechRate)
    static let defaultPitch = 1.0
    static let defaultVolume = 1.0
}

@MainActor
final class CoachSpeechService: ObservableObject {
    private let synthesizer = AVSpeechSynthesizer()
    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    var availableVoiceOptions: [CoachVoiceOption] {
        Self.availableVoiceOptions()
    }

    var effectiveVoice: AVSpeechSynthesisVoice? {
        selectedVoice() ?? Self.bestEnglishVoice()
    }

    var effectiveVoiceName: String {
        guard let effectiveVoice else { return "System Default" }
        return CoachVoiceOption(voice: effectiveVoice).displayName
    }

    var isSpeaking: Bool {
        synthesizer.isSpeaking
    }

    static func availableVoiceOptions() -> [CoachVoiceOption] {
        AVSpeechSynthesisVoice.speechVoices()
            .map(CoachVoiceOption.init)
            .sorted(by: voiceSort)
    }

    static func bestEnglishVoice() -> AVSpeechSynthesisVoice? {
        AVSpeechSynthesisVoice.speechVoices()
            .map(CoachVoiceOption.init)
            .filter(\.isEnglish)
            .sorted(by: voiceSort)
            .compactMap { AVSpeechSynthesisVoice(identifier: $0.identifier) }
            .first
    }

    static func voiceOption(for identifier: String) -> CoachVoiceOption? {
        AVSpeechSynthesisVoice(identifier: identifier).map(CoachVoiceOption.init)
    }

    func speak(_ phrase: String) {
        guard !phrase.isEmpty else { return }
        synthesizer.stopSpeaking(at: .immediate)

        let utterance = AVSpeechUtterance(string: phrase)
        utterance.voice = effectiveVoice
        utterance.rate = Float(setting(for: CoachSpeechSettings.speechRateKey, defaultValue: CoachSpeechSettings.defaultRate))
        utterance.pitchMultiplier = Float(setting(for: CoachSpeechSettings.speechPitchKey, defaultValue: CoachSpeechSettings.defaultPitch))
        utterance.volume = Float(setting(for: CoachSpeechSettings.speechVolumeKey, defaultValue: CoachSpeechSettings.defaultVolume))

        synthesizer.speak(utterance)
    }

    @discardableResult
    func speakIfIdle(_ phrase: String) -> Bool {
        guard !phrase.isEmpty, !synthesizer.isSpeaking else { return false }
        speak(phrase)
        return true
    }

    func preview() {
        speak("Round one. Jab, cross. Keep moving.")
    }

    func stop() {
        synthesizer.stopSpeaking(at: .immediate)
    }

    private func selectedVoice() -> AVSpeechSynthesisVoice? {
        guard let identifier = defaults.string(forKey: CoachSpeechSettings.voiceIdentifierKey),
              !identifier.isEmpty else {
            return nil
        }

        return AVSpeechSynthesisVoice(identifier: identifier)
    }

    private func setting(for key: String, defaultValue: Double) -> Double {
        if defaults.object(forKey: key) == nil {
            return defaultValue
        }
        return defaults.double(forKey: key)
    }

    private static func voiceSort(_ lhs: CoachVoiceOption, _ rhs: CoachVoiceOption) -> Bool {
        if lhs.qualityRank != rhs.qualityRank {
            return lhs.qualityRank > rhs.qualityRank
        }
        if lhs.isEnglish != rhs.isEnglish {
            return lhs.isEnglish
        }
        if lhs.isUSEnglish != rhs.isUSEnglish {
            return lhs.isUSEnglish
        }
        if lhs.languageLabel != rhs.languageLabel {
            return lhs.languageLabel.localizedCaseInsensitiveCompare(rhs.languageLabel) == .orderedAscending
        }
        return lhs.name.localizedCaseInsensitiveCompare(rhs.name) == .orderedAscending
    }
}
