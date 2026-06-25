import Foundation

struct Workout: Identifiable, Hashable {
    let id: UUID
    var name: String
    var difficulty: String?
    var focus: String?
    var subtitle: String?
    var roundDuration: TimeInterval
    var restDuration: TimeInterval
    var rounds: [WorkoutRound]
    var createdAt: Date
    var updatedAt: Date

    init(
        id: UUID = UUID(),
        name: String,
        difficulty: String? = nil,
        focus: String? = nil,
        subtitle: String? = nil,
        roundDuration: TimeInterval,
        restDuration: TimeInterval,
        rounds: [WorkoutRound],
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.name = name
        self.difficulty = difficulty
        self.focus = focus
        self.subtitle = subtitle
        self.roundDuration = roundDuration
        self.restDuration = restDuration
        self.rounds = rounds
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}

extension Workout {
    static let focusOptions = ["Boxing", "Kickboxing", "Kicks", "Defense", "Footwork", "Power", "Mixed"]

    static let sample = sampleWorkouts[0]

    static let sampleWorkouts: [Workout] = {
        let now = Date()

        return [
            Workout(
                name: "Boxing Basics",
                difficulty: "Beginner",
                focus: "Boxing Fundamentals",
                subtitle: "Straight punches, hooks, body-head changes, and movement around the bag.",
                roundDuration: 180,
                restDuration: 60,
                rounds: [
                    sampleRound(0, "Boxing", "Jab, cross", ["Jab", "Cross"]),
                    sampleRound(1, "Boxing", "Double jab, cross", ["Jab", "Jab", "Cross"]),
                    sampleRound(2, "Boxing", "Jab, cross, lead hook", ["Jab", "Cross", "Lead Hook"]),
                    sampleRound(3, "Boxing", "Cross, lead hook, cross", ["Cross", "Lead Hook", "Cross"]),
                    sampleRound(4, "Boxing", "Jab to body, cross to head, step out", ["Jab", "Cross", "Step Right"]),
                    sampleRound(5, "Boxing", "Freestyle boxing: straight punches, hooks, move around the bag", ["Jab", "Cross", "Lead Hook", "Rear Hook", "Circle Left", "Circle Right"])
                ],
                createdAt: now,
                updatedAt: now
            ),
            Workout(
                name: "Kickboxing Foundations",
                difficulty: "Beginner/Intermediate",
                focus: "Punches, Kicks, Knees",
                subtitle: "Foundational bag rounds blending boxing entries with kicks, teeps, and knees.",
                roundDuration: 240,
                restDuration: 60,
                rounds: [
                    sampleRound(0, "Kickboxing", "Jab, cross, rear low kick", ["Jab", "Cross", "Low Kick"]),
                    sampleRound(1, "Kickboxing", "Jab, cross, lead hook, rear body kick", ["Jab", "Cross", "Lead Hook", "Body Kick"]),
                    sampleRound(2, "Kickboxing", "Teep, cross, lead hook, rear knee", ["Lead Teep", "Cross", "Lead Hook", "Knee"]),
                    sampleRound(3, "Kickboxing", "Freestyle kickboxing: punches, kicks, knees, reset", ["Jab", "Cross", "Low Kick", "Body Kick", "Knee", "Reset"])
                ],
                createdAt: now,
                updatedAt: now
            ),
            Workout(
                name: "Defense and Footwork",
                difficulty: "Beginner/Intermediate",
                focus: "Movement, Defense, Angles",
                subtitle: "Defensive reactions, pivots, angle changes, and controlled counters.",
                roundDuration: 180,
                restDuration: 60,
                rounds: [
                    sampleRound(0, "Footwork", "Jab, cross, step left", ["Jab", "Cross", "Step Left"]),
                    sampleRound(1, "Defense", "Jab, slip right, cross", ["Jab", "Slip Right", "Cross"]),
                    sampleRound(2, "Footwork", "Cross, lead hook, pivot out", ["Cross", "Lead Hook", "Pivot"]),
                    sampleRound(3, "Defense", "Jab, cross, roll, lead hook", ["Jab", "Cross", "Roll", "Lead Hook"]),
                    sampleRound(4, "Footwork", "Move around the bag: circle left, circle right, reset, counter", ["Circle Left", "Circle Right", "Reset", "Cross"])
                ],
                createdAt: now,
                updatedAt: now
            ),
            Workout(
                name: "Power Bag Rounds",
                difficulty: "Intermediate",
                focus: "Power Shots and Conditioning",
                subtitle: "Clean power mechanics, resets, and short heavy-bag bursts.",
                roundDuration: 180,
                restDuration: 60,
                rounds: [
                    sampleRound(0, "Power", "Jab, cross with full hip rotation", ["Jab", "Cross"]),
                    sampleRound(1, "Power", "Lead hook, rear hook", ["Lead Hook", "Rear Hook"]),
                    sampleRound(2, "Power", "Rear uppercut, lead hook, cross", ["Rear Uppercut", "Lead Hook", "Cross"]),
                    sampleRound(3, "Power", "Cross, lead hook, rear low kick", ["Cross", "Lead Hook", "Low Kick"]),
                    sampleRound(4, "Power", "Power flurry for 10 seconds, move for 10 seconds", ["Jab", "Cross", "Lead Hook", "Circle Left", "Circle Right"]),
                    sampleRound(5, "Power", "Freestyle power round: pick clean shots, reset after each combo", ["Cross", "Lead Hook", "Rear Hook", "Rear Uppercut", "Reset"])
                ],
                createdAt: now,
                updatedAt: now
            ),
            Workout(
                name: "Mixed Striking",
                difficulty: "Intermediate",
                focus: "Boxing, Kickboxing, Elbows, Knees",
                subtitle: "Eight rounds of mixed heavy-bag striking with defense and resets.",
                roundDuration: 180,
                restDuration: 60,
                rounds: [
                    sampleRound(0, "Boxing", "Jab, cross, lead hook", ["Jab", "Cross", "Lead Hook"]),
                    sampleRound(1, "Kickboxing", "Jab, cross, rear low kick", ["Jab", "Cross", "Low Kick"]),
                    sampleRound(2, "Kickboxing", "Lead teep, cross, lead hook", ["Lead Teep", "Cross", "Lead Hook"]),
                    sampleRound(3, "Kickboxing", "Cross, lead hook, rear knee", ["Cross", "Lead Hook", "Knee"]),
                    sampleRound(4, "Mixed", "Jab, cross, lead elbow", ["Jab", "Cross", "Lead Elbow"]),
                    sampleRound(5, "Defense", "Slip, cross, lead hook, pivot", ["Slip Right", "Cross", "Lead Hook", "Pivot"]),
                    sampleRound(6, "Mixed", "Freestyle kickboxing: punches, kicks, knees, elbows", ["Jab", "Cross", "Low Kick", "Body Kick", "Knee", "Lead Elbow"]),
                    sampleRound(7, "Mixed", "Burnout: nonstop straight punches, then move and reset", ["Jab", "Cross", "Circle Left", "Circle Right", "Reset"])
                ],
                createdAt: now,
                updatedAt: now
            )
        ]
    }()

    static func blank() -> Workout {
        Workout(
            name: "New Heavy Bag Workout",
            difficulty: "Custom",
            focus: "Mixed",
            subtitle: nil,
            roundDuration: 180,
            restDuration: 60,
            rounds: [
                WorkoutRound(orderIndex: 0, focusLabel: "Boxing", techniques: TechniqueLibrary.named(["Jab", "Cross"]))
            ]
        )
    }

    func preparedForSaving(updatedAt: Date = Date()) -> Workout {
        var copy = self
        copy.rounds = copy.rounds.enumerated().map { index, round in
            var updatedRound = round
            updatedRound.orderIndex = index
            return updatedRound
        }
        copy.updatedAt = updatedAt
        return copy
    }

    func duplicated(at date: Date = Date()) -> Workout {
        Workout(
            name: "\(name) Copy",
            difficulty: difficulty,
            focus: focus,
            subtitle: subtitle,
            roundDuration: roundDuration,
            restDuration: restDuration,
            rounds: rounds.enumerated().map { index, round in
                round.duplicated(orderIndex: index)
            },
            createdAt: date,
            updatedAt: date
        )
    }

    var estimatedDurationMinutes: Int {
        let totalSeconds = (roundDuration * Double(rounds.count)) + (restDuration * Double(max(rounds.count - 1, 0)))
        return Int(ceil(totalSeconds / 60.0))
    }

    private static func sampleRound(_ index: Int, _ focus: String, _ callout: String, _ techniqueNames: [String]) -> WorkoutRound {
        WorkoutRound(
            orderIndex: index,
            focusLabel: focus,
            customCallout: callout,
            techniques: TechniqueLibrary.named(techniqueNames)
        )
    }
}
