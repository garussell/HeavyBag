import SwiftUI

struct WorkoutPlannerView: View {
    @Binding var workout: Workout
    let mode: PlannerMode
    let onSave: () -> Void
    let onWorkoutChanged: () -> Void

    var body: some View {
        NavigationStack {
            Form {
                Section("Workout") {
                    TextField("Name", text: $workout.name)

                    Stepper(value: roundCountBinding, in: 1...12) {
                        LabeledContent("Rounds", value: "\(workout.rounds.count)")
                    }

                    durationStepper("Round Duration", seconds: $workout.roundDuration, range: 30...600)
                    durationStepper("Rest Duration", seconds: $workout.restDuration, range: 15...300)
                }

                Section("Rounds") {
                    ForEach(workout.rounds.indices, id: \.self) { index in
                        RoundEditorView(
                            round: $workout.rounds[index],
                            roundNumber: index + 1
                        )
                    }
                    .onMove(perform: moveRounds)
                    .onDelete(perform: deleteRounds)

                    Button {
                        addRound()
                    } label: {
                        Label("Add Round", systemImage: "plus.circle")
                    }
                }

                if mode == .creating {
                    Section {
                        Button {
                            onSave()
                        } label: {
                            Label(mode.saveButtonTitle, systemImage: "tray.and.arrow.down.fill")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.borderedProminent)
                        .disabled(workout.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    }
                }
            }
            .navigationTitle(mode.title)
            .onChange(of: workout) { _, _ in
                onWorkoutChanged()
            }
        }
    }

    private var roundCountBinding: Binding<Int> {
        Binding {
            workout.rounds.count
        } set: { newCount in
            setRoundCount(newCount)
        }
    }

    private func setRoundCount(_ newCount: Int) {
        if newCount > workout.rounds.count {
            let roundsToAdd = newCount - workout.rounds.count
            for _ in 0..<roundsToAdd {
                addRound()
            }
        } else if newCount < workout.rounds.count {
            workout.rounds.removeLast(workout.rounds.count - newCount)
            normalizeRoundOrder()
        }
    }

    private func addRound() {
        workout.rounds.append(
            WorkoutRound(
                orderIndex: workout.rounds.count,
                focusLabel: "Mixed",
                techniques: []
            )
        )
        normalizeRoundOrder()
    }

    private func moveRounds(from source: IndexSet, to destination: Int) {
        workout.rounds.move(fromOffsets: source, toOffset: destination)
        normalizeRoundOrder()
    }

    private func deleteRounds(at offsets: IndexSet) {
        workout.rounds.remove(atOffsets: offsets)
        if workout.rounds.isEmpty {
            addRound()
        }
        normalizeRoundOrder()
    }

    private func normalizeRoundOrder() {
        for index in workout.rounds.indices {
            workout.rounds[index].orderIndex = index
        }
    }

    private func durationStepper(
        _ title: String,
        seconds: Binding<TimeInterval>,
        range: ClosedRange<Int>
    ) -> some View {
        Stepper(value: durationBinding(seconds, range: range), in: range, step: 15) {
            LabeledContent(title, value: formatDuration(Int(seconds.wrappedValue)))
        }
    }

    private func durationBinding(
        _ seconds: Binding<TimeInterval>,
        range: ClosedRange<Int>
    ) -> Binding<Int> {
        Binding {
            Int(seconds.wrappedValue)
        } set: { newValue in
            seconds.wrappedValue = TimeInterval(min(max(newValue, range.lowerBound), range.upperBound))
        }
    }

    private func formatDuration(_ seconds: Int) -> String {
        let minutes = seconds / 60
        let remainingSeconds = seconds % 60
        return "\(minutes):\(String(format: "%02d", remainingSeconds))"
    }
}
