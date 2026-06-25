import SwiftUI

struct SavedWorkoutsView: View {
    @ObservedObject var store: WorkoutStore
    @Binding var selectedWorkoutID: Workout.ID?

    let onCreateWorkout: () -> Void
    let onEditWorkout: (Workout) -> Void
    let onStartWorkout: (Workout) -> Void

    @State private var workoutPendingDelete: Workout?

    var body: some View {
        NavigationStack {
            workoutList
            .navigationTitle("Saved Workouts")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        onCreateWorkout()
                    } label: {
                        Label("Create Workout", systemImage: "plus")
                    }
                }
            }
            .overlay {
                if store.workouts.isEmpty {
                    ContentUnavailableView(
                        "No Saved Workouts",
                        systemImage: "figure.boxing",
                        description: Text("Create a boxing or kickboxing bag workout to get started.")
                    )
                }
            }
            .alert("Delete Fight Plan?", isPresented: isDeleteAlertPresented) {
                Button("Delete", role: .destructive) {
                    if let workoutPendingDelete {
                        delete(workoutPendingDelete)
                    }
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text(deleteMessage)
            }
        }
    }

    private var isDeleteAlertPresented: Binding<Bool> {
        Binding {
            workoutPendingDelete != nil
        } set: { isPresented in
            if !isPresented {
                workoutPendingDelete = nil
            }
        }
    }

    private var deleteMessage: String {
        guard let workoutPendingDelete else {
            return "Delete this fight plan from your saved workouts?"
        }
        return "Delete \"\(workoutPendingDelete.name)\" from your saved workouts?"
    }

    private var workoutList: some View {
        List {
            ForEach(store.workouts) { workout in
                workoutNavigationLink(workout)
                .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                    deleteSwipeButton(workout)
                    duplicateSwipeButton(workout)
                }
                .swipeActions(edge: .leading, allowsFullSwipe: true) {
                    startSwipeButton(workout)
                }
            }
        }
    }

    private func workoutNavigationLink(_ workout: Workout) -> some View {
        NavigationLink {
            workoutDetail(workout)
        } label: {
            SavedWorkoutRow(workout: workout, isSelected: selectedWorkoutID == workout.id)
        }
        .contextMenu {
            Button {
                onEditWorkout(workout)
            } label: {
                Label("Edit Fight Plan", systemImage: "pencil")
            }

            Button {
                selectedWorkoutID = store.duplicate(workout)
            } label: {
                Label("Duplicate Fight Plan", systemImage: "doc.on.doc")
            }

            Button(role: .destructive) {
                workoutPendingDelete = workout
            } label: {
                Label("Delete Fight Plan", systemImage: "trash")
            }
        }
    }

    private func workoutDetail(_ workout: Workout) -> some View {
        WorkoutDetailView(
            workout: workout,
            isSelected: selectedWorkoutID == workout.id,
            onStart: {
                selectedWorkoutID = workout.id
                onStartWorkout(workout)
            },
            onEdit: {
                onEditWorkout(workout)
            },
            onDuplicate: {
                selectedWorkoutID = store.duplicate(workout)
            },
            onDelete: {
                workoutPendingDelete = workout
            }
        )
    }

    private func startSwipeButton(_ workout: Workout) -> some View {
        Button {
            selectedWorkoutID = workout.id
            onStartWorkout(workout)
        } label: {
            Label("Start", systemImage: "play.fill")
        }
        .tint(.green)
    }

    private func duplicateSwipeButton(_ workout: Workout) -> some View {
        Button {
            selectedWorkoutID = store.duplicate(workout)
        } label: {
            Label("Duplicate Fight Plan", systemImage: "doc.on.doc")
        }
        .tint(.blue)
    }

    private func deleteSwipeButton(_ workout: Workout) -> some View {
        Button(role: .destructive) {
            workoutPendingDelete = workout
        } label: {
            Label("Delete Fight Plan", systemImage: "trash")
        }
    }

    private func delete(_ workout: Workout) {
        store.delete(workout)
        if selectedWorkoutID == workout.id {
            selectedWorkoutID = store.workouts.first?.id
        }
    }
}

private struct SavedWorkoutRow: View {
    let workout: Workout
    let isSelected: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline) {
                Text(workout.name)
                    .font(.headline)

                Spacer()

                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(.green)
                }
            }

            HStack(spacing: 8) {
                Label("\(workout.rounds.count) rounds", systemImage: "number")
                Text("\(formatDuration(workout.roundDuration)) / \(formatDuration(workout.restDuration)) rest")
            }
            .font(.subheadline)
            .foregroundStyle(.secondary)

            if let metadata = workoutMetadata(for: workout) {
                Text(metadata)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
            }

            Text("Updated \(workout.updatedAt.formatted(date: .abbreviated, time: .shortened))")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 4)
    }
}

private struct WorkoutDetailView: View {
    let workout: Workout
    let isSelected: Bool
    let onStart: () -> Void
    let onEdit: () -> Void
    let onDuplicate: () -> Void
    let onDelete: () -> Void

    var body: some View {
        List {
            Section("Fight Plan") {
                VStack(alignment: .leading, spacing: 10) {
                    Text(workout.name)
                        .font(.title2.weight(.bold))

                    Text("\(workout.rounds.count) rounds • \(formatDuration(workout.roundDuration)) work • \(formatDuration(workout.restDuration)) rest")
                        .foregroundStyle(.secondary)

                    if let subtitle = workout.subtitle {
                        Text(subtitle)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }

                    if let metadata = workoutMetadata(for: workout) {
                        Text(metadata)
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.secondary)
                    }

                    Text("Estimated time: \(workout.estimatedDurationMinutes) min")
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    Text("Updated \(workout.updatedAt.formatted(date: .abbreviated, time: .shortened))")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .padding(.vertical, 4)
            }

            Section {
                Button {
                    onStart()
                } label: {
                    Label("Start Workout", systemImage: "play.fill")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
            }

            Section("Manage Fight Plan") {
                Button {
                    onEdit()
                } label: {
                    Label("Edit Fight Plan", systemImage: "pencil")
                }

                Button {
                    onDuplicate()
                } label: {
                    Label("Duplicate Fight Plan", systemImage: "doc.on.doc")
                }

                Button(role: .destructive) {
                    onDelete()
                } label: {
                    Label("Delete Fight Plan", systemImage: "trash")
                }
            }

            Section("Rounds") {
                ForEach(workout.rounds.sorted(by: { $0.orderIndex < $1.orderIndex })) { round in
                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Text("Round \(round.orderIndex + 1)")
                                .font(.headline)
                            Spacer()
                            if let focusLabel = round.focusLabel {
                                Text(focusLabel)
                                    .font(.caption.weight(.semibold))
                                    .foregroundStyle(.secondary)
                            }
                        }

                        Text(round.calloutText)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.vertical, 2)
                }
            }
        }
        .navigationTitle("Workout")
    }
}

private func formatDuration(_ timeInterval: TimeInterval) -> String {
    let seconds = max(Int(timeInterval), 0)
    let minutes = seconds / 60
    let remainingSeconds = seconds % 60
    return "\(minutes):\(String(format: "%02d", remainingSeconds))"
}

private func workoutMetadata(for workout: Workout) -> String? {
    [workout.difficulty, workout.focus]
        .compactMap { value in
            let trimmedValue = value?.trimmingCharacters(in: .whitespacesAndNewlines)
            return trimmedValue?.isEmpty == false ? trimmedValue : nil
        }
        .joined(separator: " • ")
        .nilIfEmpty
}

private extension String {
    var nilIfEmpty: String? {
        isEmpty ? nil : self
    }
}
