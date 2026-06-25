import Foundation

nonisolated enum CoachCalloutEventType: String {
    case roundIntro
    case comboReminder
    case coachingCue
    case timeWarning
}

nonisolated struct CoachCalloutEvent: Identifiable, Equatable {
    let id = UUID()
    let fireTimeSeconds: Int
    let text: String
    let type: CoachCalloutEventType
}

nonisolated struct CoachCalloutScheduleBuilder {
    var includesTimeWarnings = false

    private let coachingCues = [
        "Keep your guard up.",
        "Stay light on your feet.",
        "Breathe and reset.",
        "Move around the bag.",
        "Hands back to your face."
    ]

    func buildCoachCalloutSchedule(for round: WorkoutRound, duration: Int) -> [CoachCalloutEvent] {
        let roundDuration = max(duration, 1)
        let comboTexts = comboReminderTexts(for: round)
        var events = [
            CoachCalloutEvent(
                fireTimeSeconds: 0,
                text: round.calloutText,
                type: .roundIntro
            )
        ]

        let finalQuietBuffer = Self.finalQuietBuffer(for: roundDuration)
        let latestFireTime = roundDuration - finalQuietBuffer
        let followUpCount = followUpCount(for: roundDuration)

        guard followUpCount > 0, latestFireTime > 0 else {
            return events
        }

        let interval = Double(roundDuration) / Double(followUpCount + 1)
        var usedFireTimes = Set<Int>()
        var comboIndex = 0
        var cueIndex = 0

        for index in 0..<followUpCount {
            let fireTime = Int((Double(index + 1) * interval).rounded())
            guard fireTime > 0, fireTime < latestFireTime, !usedFireTimes.contains(fireTime) else {
                continue
            }

            usedFireTimes.insert(fireTime)

            let type = eventType(forFollowUpAt: index, totalFollowUps: followUpCount)
            let text: String

            switch type {
            case .comboReminder:
                text = comboTexts[comboIndex % comboTexts.count]
                comboIndex += 1
            case .coachingCue:
                text = coachingCues[cueIndex % coachingCues.count]
                cueIndex += 1
            case .roundIntro, .timeWarning:
                continue
            }

            events.append(
                CoachCalloutEvent(
                    fireTimeSeconds: fireTime,
                    text: text,
                    type: type
                )
            )
        }

        if includesTimeWarnings {
            appendTimeWarnings(to: &events, duration: roundDuration, usedFireTimes: usedFireTimes)
        }

        return events.sorted { $0.fireTimeSeconds < $1.fireTimeSeconds }
    }

    static func finalQuietBuffer(for duration: Int) -> Int {
        duration < 90 ? 8 : 10
    }

    private func followUpCount(for duration: Int) -> Int {
        switch duration {
        case ..<50:
            0
        case ..<85:
            1
        case ..<135:
            2
        case ..<215:
            3
        default:
            min(6, max(4, Int((Double(duration) / 45.0).rounded())))
        }
    }

    private func eventType(forFollowUpAt index: Int, totalFollowUps: Int) -> CoachCalloutEventType {
        guard totalFollowUps > 2 else { return .comboReminder }

        if index == totalFollowUps - 1 || index.isMultiple(of: 2) {
            return .comboReminder
        }

        return .coachingCue
    }

    private func comboReminderTexts(for round: WorkoutRound) -> [String] {
        if let customCallout = round.customCallout?.trimmingCharacters(in: .whitespacesAndNewlines),
           !customCallout.isEmpty {
            let splitCallouts = customCallout
                .components(separatedBy: CharacterSet(charactersIn: "\n;|"))
                .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
                .filter { !$0.isEmpty }

            return splitCallouts.isEmpty ? [customCallout] : splitCallouts
        }

        return [round.calloutText]
    }

    private func appendTimeWarnings(
        to events: inout [CoachCalloutEvent],
        duration: Int,
        usedFireTimes: Set<Int>
    ) {
        let thirtySecondsRemaining = duration - 30
        let finalQuietBuffer = Self.finalQuietBuffer(for: duration)

        guard thirtySecondsRemaining > 0,
              thirtySecondsRemaining < duration - finalQuietBuffer,
              !usedFireTimes.contains(thirtySecondsRemaining) else {
            return
        }

        events.append(
            CoachCalloutEvent(
                fireTimeSeconds: thirtySecondsRemaining,
                text: "Thirty seconds left.",
                type: .timeWarning
            )
        )
    }
}
