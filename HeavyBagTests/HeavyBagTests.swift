//
//  HeavyBagTests.swift
//  HeavyBagTests
//
//  Created by Allen Russell on 6/12/26.
//

import Testing
@testable import HeavyBag

struct HeavyBagTests {

    @Test func threeMinuteRoundSpacesCalloutsAwayFromBell() {
        let round = WorkoutRound(
            techniques: TechniqueLibrary.named(["Jab", "Cross"])
        )

        let schedule = CoachCalloutScheduleBuilder()
            .buildCoachCalloutSchedule(for: round, duration: 180)

        #expect(schedule.map(\.fireTimeSeconds) == [0, 45, 90, 135])
        #expect(schedule.map(\.type) == [.roundIntro, .comboReminder, .coachingCue, .comboReminder])
        #expect(schedule.filter { $0.type == .comboReminder }.allSatisfy { $0.text == "Jab, Cross" })
        #expect(schedule.allSatisfy { $0.fireTimeSeconds < 170 })
    }

    @Test func oneMinuteRoundUsesOneSafeComboReminder() {
        let round = WorkoutRound(
            techniques: TechniqueLibrary.named(["Jab", "Cross"])
        )

        let schedule = CoachCalloutScheduleBuilder()
            .buildCoachCalloutSchedule(for: round, duration: 60)

        #expect(schedule.map(\.fireTimeSeconds) == [0, 30])
        #expect(schedule.map(\.type) == [.roundIntro, .comboReminder])
        #expect(schedule[1].text == "Jab, Cross")
        #expect(schedule.allSatisfy { $0.fireTimeSeconds < 52 })
    }

    @Test func customComboCalloutsRotateWithoutSplittingCommas() {
        let round = WorkoutRound(
            customCallout: "Jab, cross; Lead hook, cross",
            techniques: TechniqueLibrary.named(["Jab", "Cross", "Lead Hook"])
        )

        let schedule = CoachCalloutScheduleBuilder()
            .buildCoachCalloutSchedule(for: round, duration: 240)

        let comboReminders = schedule.filter { $0.type == .comboReminder }.map(\.text)

        #expect(comboReminders == ["Jab, cross", "Lead hook, cross", "Jab, cross"])
    }

}
