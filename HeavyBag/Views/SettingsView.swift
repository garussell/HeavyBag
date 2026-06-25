import SwiftUI

struct SettingsView: View {
    @AppStorage(CoachSpeechSettings.voiceIdentifierKey) private var selectedVoiceIdentifier = ""
    @AppStorage(CoachSpeechSettings.speechRateKey) private var speechRate = CoachSpeechSettings.defaultRate
    @AppStorage(CoachSpeechSettings.speechPitchKey) private var speechPitch = CoachSpeechSettings.defaultPitch
    @AppStorage(CoachSpeechSettings.speechVolumeKey) private var speechVolume = CoachSpeechSettings.defaultVolume
    @AppStorage(AudioCueSettings.selectedBellStyleKey) private var selectedBellStyle = AudioCueSettings.defaultBellStyle.rawValue
    @AppStorage(AudioCueSettings.bellVolumeKey) private var bellVolume = AudioCueSettings.defaultBellVolume

    @State private var voiceSearchText = ""
    @StateObject private var coachSpeechService = CoachSpeechService()
    @StateObject private var audioCueService = AudioCueService()

    private var voiceOptions: [CoachVoiceOption] {
        coachSpeechService.availableVoiceOptions
    }

    private var filteredVoiceOptions: [CoachVoiceOption] {
        let searchText = voiceSearchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !searchText.isEmpty else { return voiceOptions }

        return voiceOptions.filter { voice in
            voice.name.localizedCaseInsensitiveContains(searchText)
                || voice.language.localizedCaseInsensitiveContains(searchText)
                || voice.languageLabel.localizedCaseInsensitiveContains(searchText)
                || voice.qualityLabel.localizedCaseInsensitiveContains(searchText)
                || voice.identifier.localizedCaseInsensitiveContains(searchText)
        }
    }

    private var voiceSections: [VoiceQualitySection] {
        [
            VoiceQualitySection(title: "Premium Voices", voices: filteredVoiceOptions.filter { $0.qualityLabel == "Premium" }),
            VoiceQualitySection(title: "Enhanced Voices", voices: filteredVoiceOptions.filter { $0.qualityLabel == "Enhanced" }),
            VoiceQualitySection(title: "Default Voices", voices: filteredVoiceOptions.filter { $0.qualityLabel == "Default" })
        ].filter { !$0.voices.isEmpty }
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Coach Voice") {
                    LabeledContent("Selected", value: selectedVoiceName)

                    TextField("Search voices", text: $voiceSearchText)
                        .textInputAutocapitalization(.never)
                        .disableAutocorrection(true)

                    bestAvailableVoiceRow

                    ForEach(voiceSections) { section in
                        DisclosureGroup(section.title) {
                            ForEach(section.voices) { voice in
                                voiceRow(voice)
                            }
                        }
                    }

                    Button {
                        coachSpeechService.preview()
                    } label: {
                        Label("Preview Coach", systemImage: "speaker.wave.2.fill")
                    }
                }

                Section("Audio") {
                    Picker("Bell Style", selection: $selectedBellStyle) {
                        ForEach(BellStyle.allCases) { style in
                            Text(style.displayName)
                                .tag(style.rawValue)
                        }
                    }

                    sliderRow(
                        title: "Bell Volume",
                        value: $bellVolume,
                        range: 0.0...1.0,
                        displayValue: "\(Int(bellVolume * 100))%"
                    )

                    sliderRow(
                        title: "Coach Volume",
                        value: $speechVolume,
                        range: 0.5...1.0,
                        displayValue: "\(Int(speechVolume * 100))%"
                    )

                    Button {
                        audioCueService.previewBell()
                    } label: {
                        Label("Preview Round Bell", systemImage: "bell.fill")
                    }
                }

                Section("Round Callouts") {
                    sliderRow(
                        title: "Speech Rate",
                        value: $speechRate,
                        range: 0.35...0.62,
                        displayValue: String(format: "%.2f", speechRate)
                    )

                    sliderRow(
                        title: "Pitch",
                        value: $speechPitch,
                        range: 0.8...1.2,
                        displayValue: String(format: "%.2f", speechPitch)
                    )
                }

                Section("Coach Voice Diagnostics") {
                    LabeledContent("Available Voices", value: "\(voiceOptions.count)")
                    LabeledContent("Selected Identifier", value: selectedVoiceIdentifier.isEmpty ? "Best Available" : selectedVoiceIdentifier)
                    LabeledContent("Selected Quality", value: selectedVoiceQuality)
                }
                .font(.caption)
                .foregroundStyle(.secondary)
            }
            .navigationTitle("Settings")
            .onAppear {
                migrateOldBellStyleIfNeeded()
            }
        }
    }

    private var selectedVoiceName: String {
        if selectedVoiceIdentifier.isEmpty {
            return coachSpeechService.effectiveVoiceName
        }

        return voiceOptions.first { $0.id == selectedVoiceIdentifier }?.displayName ?? coachSpeechService.effectiveVoiceName
    }

    private var selectedVoiceQuality: String {
        if let selectedVoice = voiceOptions.first(where: { $0.id == selectedVoiceIdentifier }) {
            return selectedVoice.qualityLabel
        }

        return coachSpeechService.effectiveVoice.map { CoachVoiceOption(voice: $0).qualityLabel } ?? "System Default"
    }

    private var bestAvailableVoiceRow: some View {
        Button {
            selectedVoiceIdentifier = ""
        } label: {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Best Available")
                    Text("Best English coach voice available on this iPhone")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                if selectedVoiceIdentifier.isEmpty {
                    Image(systemName: "checkmark")
                        .foregroundStyle(.tint)
                }
            }
        }
        .buttonStyle(.plain)
    }

    private func voiceRow(_ voice: CoachVoiceOption) -> some View {
        Button {
            selectedVoiceIdentifier = voice.identifier
        } label: {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(voice.displayName)

                    if !voice.isEnglish {
                        Text("Non-English voice")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }

                Spacer()

                if selectedVoiceIdentifier == voice.identifier {
                    Image(systemName: "checkmark")
                        .foregroundStyle(.tint)
                }
            }
        }
        .buttonStyle(.plain)
    }

    private func sliderRow(
        title: String,
        value: Binding<Double>,
        range: ClosedRange<Double>,
        displayValue: String
    ) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(title)
                Spacer()
                Text(displayValue)
                    .foregroundStyle(.secondary)
            }

            Slider(value: value, in: range)
        }
    }

    private func migrateOldBellStyleIfNeeded() {
        guard BellStyle(rawValue: selectedBellStyle) == nil else { return }
        selectedBellStyle = AudioCueSettings.defaultBellStyle.rawValue
    }
}

private struct VoiceQualitySection: Identifiable {
    let title: String
    let voices: [CoachVoiceOption]

    var id: String {
        title
    }
}
