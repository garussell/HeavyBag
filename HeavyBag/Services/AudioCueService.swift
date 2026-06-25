import AVFoundation
import Combine
import Foundation
import SwiftUI

enum AudioCueSettings {
    static let selectedBellStyleKey = "selectedBellStyle"
    static let bellVolumeKey = "bellVolume"

    static let defaultBellStyle = BellStyle.singleBell
    static let defaultBellVolume = 0.9
}

@MainActor
final class AudioCueService: ObservableObject {
    @AppStorage(AudioCueSettings.selectedBellStyleKey) private var selectedBellStyle = AudioCueSettings.defaultBellStyle.rawValue
    @AppStorage(AudioCueSettings.bellVolumeKey) private var bellVolume = AudioCueSettings.defaultBellVolume

    private let engine = AVAudioEngine()
    private let player = AVAudioPlayerNode()
    private let sampleRate = 44_100.0
    private let format: AVAudioFormat

    init() {
        format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 1)!
        engine.attach(player)
        engine.connect(player, to: engine.mainMixerNode, format: format)
    }

    @discardableResult
    func previewBell() -> TimeInterval {
        playBell()
    }

    @discardableResult
    func playRoundStartBell() -> TimeInterval {
        playBell()
    }

    @discardableResult
    func playRoundEndBell() -> TimeInterval {
        playBell()
    }

    @discardableResult
    func playWorkoutCompleteBell() -> TimeInterval {
        playBell()
    }

    func stop() {
        player.stop()
    }

    private func playBell() -> TimeInterval {
        stop()

        let style = BellStyle(rawValue: selectedBellStyle) ?? AudioCueSettings.defaultBellStyle
        guard style != .none else {
            return 0.0
        }

        do {
            try AVAudioSession.sharedInstance().setCategory(.playback, mode: .default, options: [.duckOthers])
            try AVAudioSession.sharedInstance().setActive(true)

            if !engine.isRunning {
                try engine.start()
            }
        } catch {
            print("Could not prepare generated round bell audio: \(error.localizedDescription)")
            return 0.0
        }

        let cues = generatedCues(for: style)
        guard !cues.isEmpty else {
            return 0.0
        }

        player.volume = Float(bellVolume)

        for cue in cues {
            player.scheduleBuffer(makeToneBuffer(for: cue), at: nil, options: [])

            if cue.gap > 0 {
                player.scheduleBuffer(makeSilenceBuffer(duration: cue.gap), at: nil, options: [])
            }
        }

        player.play()
        return cues.reduce(0.0) { $0 + $1.duration + $1.gap } + 0.08
    }

    private func generatedCues(for style: BellStyle) -> [GeneratedCue] {
        switch style {
        case .singleBell:
            [GeneratedCue(frequency: 880, duration: 0.5, gap: 0.0, shape: .bell)]
        case .doubleBell:
            [
                GeneratedCue(frequency: 880, duration: 0.42, gap: 0.16, shape: .bell),
                GeneratedCue(frequency: 880, duration: 0.42, gap: 0.0, shape: .bell)
            ]
        case .tripleBell:
            [
                GeneratedCue(frequency: 880, duration: 0.36, gap: 0.13, shape: .bell),
                GeneratedCue(frequency: 880, duration: 0.36, gap: 0.13, shape: .bell),
                GeneratedCue(frequency: 880, duration: 0.36, gap: 0.0, shape: .bell)
            ]
        case .digitalBeep:
            [GeneratedCue(frequency: 1_450, duration: 0.18, gap: 0.0, shape: .beep)]
        case .gymBeep:
            [
                GeneratedCue(frequency: 620, duration: 0.22, gap: 0.12, shape: .beep),
                GeneratedCue(frequency: 620, duration: 0.22, gap: 0.0, shape: .beep)
            ]
        case .none:
            []
        }
    }

    private func makeToneBuffer(for cue: GeneratedCue) -> AVAudioPCMBuffer {
        let frameCount = AVAudioFrameCount(sampleRate * cue.duration)
        let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount)!
        buffer.frameLength = frameCount

        guard let samples = buffer.floatChannelData?[0] else {
            return buffer
        }

        for frame in 0..<Int(frameCount) {
            let time = Double(frame) / sampleRate
            let envelope = envelope(for: cue.shape, time: time, duration: cue.duration)
            let signal = signal(for: cue.shape, frequency: cue.frequency, time: time)
            samples[frame] = Float(signal * envelope)
        }

        return buffer
    }

    private func makeSilenceBuffer(duration: TimeInterval) -> AVAudioPCMBuffer {
        let frameCount = AVAudioFrameCount(sampleRate * duration)
        let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount)!
        buffer.frameLength = frameCount
        return buffer
    }

    private func signal(for shape: ToneShape, frequency: Double, time: TimeInterval) -> Double {
        let base = sin(2.0 * .pi * frequency * time)

        switch shape {
        case .bell:
            let octave = 0.45 * sin(2.0 * .pi * frequency * 2.01 * time)
            let shimmer = 0.22 * sin(2.0 * .pi * frequency * 3.03 * time)
            return (base + octave + shimmer) * 0.34
        case .beep:
            return base * 0.45
        }
    }

    private func envelope(for shape: ToneShape, time: TimeInterval, duration: TimeInterval) -> Double {
        let attack = min(time / 0.012, 1.0)
        let release = max((duration - time) / 0.035, 0.0)
        let fade = min(attack, release, 1.0)

        switch shape {
        case .bell:
            return exp(-5.2 * time) * fade
        case .beep:
            return fade
        }
    }
}

private struct GeneratedCue {
    let frequency: Double
    let duration: TimeInterval
    let gap: TimeInterval
    let shape: ToneShape
}

private enum ToneShape {
    case bell
    case beep
}
