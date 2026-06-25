import Combine
import Foundation

@MainActor
final class WorkoutStore: ObservableObject {
    @Published private(set) var workouts: [Workout] = []

    init() {
        load()
    }

    func load() {
        guard workouts.isEmpty else { return }
        workouts = Workout.sampleWorkouts
    }

    func workout(withID id: Workout.ID?) -> Workout? {
        guard let id else { return nil }
        return workouts.first { $0.id == id }
    }

    func saveNew(_ workout: Workout) -> Workout.ID {
        let now = Date()
        let savedWorkout = Workout(
            name: sanitizedName(workout.name),
            difficulty: workout.difficulty,
            focus: workout.focus,
            subtitle: workout.subtitle,
            roundDuration: workout.roundDuration,
            restDuration: workout.restDuration,
            rounds: preparedRounds(from: workout.rounds),
            createdAt: now,
            updatedAt: now
        )
        workouts.insert(savedWorkout, at: 0)
        return savedWorkout.id
    }

    func update(_ workout: Workout) {
        guard let index = workouts.firstIndex(where: { $0.id == workout.id }) else { return }

        var updatedWorkout = workout.preparedForSaving()
        updatedWorkout.name = sanitizedName(updatedWorkout.name)
        workouts[index] = updatedWorkout
    }

    @discardableResult
    func duplicate(_ workout: Workout) -> Workout.ID {
        let duplicatedWorkout = workout.duplicated()
        workouts.insert(duplicatedWorkout, at: 0)
        return duplicatedWorkout.id
    }

    func delete(_ workout: Workout) {
        workouts.removeAll { $0.id == workout.id }
    }

    private func preparedRounds(from rounds: [WorkoutRound]) -> [WorkoutRound] {
        rounds.enumerated().map { index, round in
            WorkoutRound(
                orderIndex: index,
                focusLabel: round.focusLabel,
                customCallout: round.customCallout,
                techniques: round.techniques
            )
        }
    }

    private func sanitizedName(_ name: String) -> String {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmedName.isEmpty ? "Heavy Bag Workout" : trimmedName
    }
}
