import AVFoundation
import Foundation

struct CoachVoiceOption: Identifiable, Hashable {
    let id: String
    let name: String
    let identifier: String
    let language: String
    let qualityLabel: String
    let qualityRank: Int
    let isEnglish: Bool
    let isUSEnglish: Bool

    init(voice: AVSpeechSynthesisVoice) {
        id = voice.identifier
        identifier = voice.identifier
        name = voice.name
        language = voice.language
        qualityLabel = Self.description(for: voice.quality)
        qualityRank = Self.rank(for: voice.quality)
        isEnglish = voice.language.lowercased().hasPrefix("en")
        isUSEnglish = voice.language.lowercased() == "en-us"
    }

    var displayName: String {
        "\(name) - \(languageLabel) - \(qualityLabel)"
    }

    var languageLabel: String {
        let parts = language.split(separator: "-").map(String.init)
        guard let languageCode = parts.first else { return language }

        let languageName = Locale.current.localizedString(forLanguageCode: languageCode) ?? languageCode.uppercased()
        guard parts.count > 1 else { return languageName }

        let regionCode = parts[1].uppercased()
        let regionName = regionCode == "GB" ? "UK" : regionCode
        return "\(languageName) \(regionName)"
    }

    private static func description(for quality: AVSpeechSynthesisVoiceQuality) -> String {
        switch quality {
        case .premium:
            "Premium"
        case .enhanced:
            "Enhanced"
        default:
            "Default"
        }
    }

    private static func rank(for quality: AVSpeechSynthesisVoiceQuality) -> Int {
        switch quality {
        case .premium:
            3
        case .enhanced:
            2
        default:
            1
        }
    }
}
