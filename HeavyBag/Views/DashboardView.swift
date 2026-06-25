import SwiftUI

struct DashboardView: View {
    let featuredWorkout: Workout
    let recentWorkouts: [Workout]
    let onStartFeaturedWorkout: () -> Void
    let onEditWorkout: (Workout) -> Void
    let onCreateWorkout: () -> Void
    let onSelectWorkout: () -> Void

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    header
                    featuredSection
                    recentSection
                    quickActions
                }
                .padding()
            }
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Heavy Bag Coach")
                .font(.largeTitle.weight(.bold))

            Text("Plan your rounds. Train with callouts.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var featuredSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Ready to Train?")
                .font(.title2.weight(.semibold))

            VStack(alignment: .leading, spacing: 14) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Current Fight Plan")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.secondary)

                    Text(featuredWorkout.name)
                        .font(.title3.weight(.bold))

                    Text(featuredSummary)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)

                    if let difficulty = featuredWorkout.difficulty {
                        Text(difficulty)
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.secondary)
                    }

                    if let focus = featuredFocus {
                        Text("Focus: \(focus)")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(.secondary)
                    }
                }

                Button {
                    onStartFeaturedWorkout()
                } label: {
                    Label("Start Workout", systemImage: "play.fill")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
            }
            .padding()
            .background(.thinMaterial)
            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        }
    }

    private var recentSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Recent Workouts")
                .font(.title2.weight(.semibold))

            VStack(spacing: 0) {
                ForEach(recentWorkouts) { workout in
                    Button {
                        onEditWorkout(workout)
                    } label: {
                        DashboardWorkoutRow(workout: workout)
                    }
                    .buttonStyle(.plain)

                    if workout.id != recentWorkouts.last?.id {
                        Divider()
                    }
                }
            }
            .background(.background)
            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        }
    }

    private var quickActions: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Quick Actions")
                .font(.title2.weight(.semibold))

            HStack(spacing: 12) {
                Button {
                    onCreateWorkout()
                } label: {
                    Label("Create Workout", systemImage: "plus")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)

                Button {
                    onSelectWorkout()
                } label: {
                    Label("Select Workout", systemImage: "books.vertical")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
            }
            .controlSize(.large)
        }
    }

    private var featuredSummary: String {
        "\(featuredWorkout.rounds.count) rounds • \(dashboardFormatDuration(featuredWorkout.roundDuration)) work / \(dashboardFormatDuration(featuredWorkout.restDuration)) rest"
    }

    private var featuredFocus: String? {
        focusSummary(for: featuredWorkout)
    }
}

private struct DashboardWorkoutRow: View {
    let workout: Workout

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .firstTextBaseline) {
                Text(workout.name)
                    .font(.headline)
                    .foregroundStyle(.primary)

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.tertiary)
            }

            Text("\(workout.rounds.count) rounds • \(dashboardFormatDuration(workout.roundDuration)) / \(dashboardFormatDuration(workout.restDuration))")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            if let difficulty = workout.difficulty {
                Text(difficulty)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
            }

            if let focus = focusSummary(for: workout) {
                Text(focus)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 12)
        .padding(.horizontal)
        .contentShape(Rectangle())
    }
}

private func focusSummary(for workout: Workout) -> String? {
    if let focus = workout.focus?.trimmingCharacters(in: .whitespacesAndNewlines),
       !focus.isEmpty {
        return focus
    }

    let focusLabels = workout.rounds.compactMap(\.focusLabel)
    guard let firstFocus = focusLabels.first else { return nil }
    return firstFocus
}

private func dashboardFormatDuration(_ timeInterval: TimeInterval) -> String {
    let seconds = max(Int(timeInterval), 0)
    let minutes = seconds / 60
    let remainingSeconds = seconds % 60
    return "\(minutes):\(String(format: "%02d", remainingSeconds))"
}
