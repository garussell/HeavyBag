import SwiftUI

struct WorkoutPlayerView: View {
    let workout: Workout
    @Environment(\.scenePhase) private var scenePhase
    @StateObject private var viewModel: WorkoutPlayerViewModel

    init(workout: Workout) {
        self.workout = workout
        _viewModel = StateObject(wrappedValue: WorkoutPlayerViewModel(workout: workout))
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                VStack(spacing: 8) {
                    Text(viewModel.sessionState.rawValue.uppercased())
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(stateColor)

                    Text("Round \(viewModel.currentRoundNumber) of \(viewModel.totalRounds)")
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(.secondary)
                }

                Text(formattedTime(viewModel.secondsRemaining))
                    .font(.system(size: 72, weight: .bold, design: .rounded))
                    .monospacedDigit()
                    .contentTransition(.numericText())

                VStack(spacing: 10) {
                    Text(viewModel.currentInstruction)
                        .font(.title2.weight(.semibold))
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(.thinMaterial)
                        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))

                    Text(viewModel.workout.name)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                controls
            }
            .padding()
            .navigationTitle("Workout")
            .onChange(of: workout) { _, newWorkout in
                viewModel.updateWorkout(newWorkout)
            }
            .onAppear {
                updateWakeLockForVisibleScene()
            }
            .onDisappear {
                viewModel.disableWakeLock()
            }
            .onChange(of: viewModel.sessionState) { _, _ in
                updateWakeLockForVisibleScene()
            }
            .onChange(of: scenePhase) { _, newPhase in
                if newPhase == .active {
                    updateWakeLockForVisibleScene()
                } else {
                    viewModel.disableWakeLock()
                }
            }
        }
    }

    private var controls: some View {
        VStack(spacing: 12) {
            HStack(spacing: 12) {
                Button {
                    viewModel.start()
                } label: {
                    Label("Start", systemImage: "play.fill")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .disabled(!viewModel.canStart)

                if viewModel.canResume {
                    Button {
                        viewModel.resume()
                    } label: {
                        Label("Resume", systemImage: "playpause.fill")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                } else {
                    Button {
                        viewModel.pause()
                    } label: {
                        Label("Pause", systemImage: "pause.fill")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                    .disabled(!viewModel.canPause)
                }
            }

            Button(role: .destructive) {
                viewModel.stop()
            } label: {
                Label("Stop", systemImage: "stop.fill")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)
            .disabled(viewModel.sessionState == .idle)
        }
        .controlSize(.large)
    }

    private var stateColor: Color {
        switch viewModel.sessionState {
        case .work:
            .green
        case .rest:
            .orange
        case .paused:
            .blue
        case .finished:
            .purple
        case .idle:
            .secondary
        }
    }

    private func formattedTime(_ seconds: Int) -> String {
        let safeSeconds = max(seconds, 0)
        let minutes = safeSeconds / 60
        let remainingSeconds = safeSeconds % 60
        return "\(minutes):\(String(format: "%02d", remainingSeconds))"
    }

    private func updateWakeLockForVisibleScene() {
        guard scenePhase == .active else {
            viewModel.disableWakeLock()
            return
        }

        viewModel.updateWakeLockForCurrentState()
    }
}
