import Combine
import Foundation

@MainActor
final class WorkoutPlayerViewModel: ObservableObject {
    @Published private(set) var workout: Workout
    @Published private(set) var sessionState: WorkoutSessionState = .idle
    @Published private(set) var currentRoundIndex = 0
    @Published private(set) var secondsRemaining: Int
    @Published private(set) var currentInstruction = "Ready"

    private let audioCueService = AudioCueService()
    private let coachSpeechService = CoachSpeechService()
    private let screenWakeLockService = ScreenWakeLockService.shared
    private let coachCalloutScheduleBuilder = CoachCalloutScheduleBuilder()
    private var timerTask: Task<Void, Never>?
    private var announcementTask: Task<Void, Never>?
    private var pausedState: WorkoutSessionState?
    private var coachCalloutSchedule: [CoachCalloutEvent] = []
    private var spokenCoachCalloutIDs = Set<CoachCalloutEvent.ID>()
    private var elapsedRoundSeconds = 0

    init(workout: Workout) {
        self.workout = workout
        self.secondsRemaining = Int(workout.roundDuration)
        self.currentInstruction = workout.rounds.first?.calloutText ?? "Ready"
    }

    deinit {
        screenWakeLockService.disable()
    }

    var currentRoundNumber: Int {
        min(currentRoundIndex + 1, max(workout.rounds.count, 1))
    }

    var totalRounds: Int {
        workout.rounds.count
    }

    var isRunning: Bool {
        sessionState == .work || sessionState == .rest
    }

    var canPause: Bool {
        isRunning
    }

    var canResume: Bool {
        sessionState == .paused
    }

    var canStart: Bool {
        sessionState == .idle || sessionState == .finished
    }

    func updateWorkout(_ workout: Workout) {
        guard !isRunning && sessionState != .paused else { return }
        self.workout = workout
        resetDisplay()
    }

    func start() {
        guard !workout.rounds.isEmpty else { return }
        stopTimer()
        screenWakeLockService.enable()
        currentRoundIndex = 0
        beginWorkRound()
    }

    func pause() {
        guard canPause else { return }
        pausedState = sessionState
        sessionState = .paused
        stopTimer()
        cancelPendingAnnouncement()
        coachSpeechService.stop()
        screenWakeLockService.disable()
    }

    func resume() {
        guard let pausedState, sessionState == .paused else { return }
        sessionState = pausedState
        self.pausedState = nil
        screenWakeLockService.enable()
        runTimer()
    }

    func stop() {
        stopTimer()
        cancelPendingAnnouncement()
        coachSpeechService.stop()
        screenWakeLockService.disable()
        sessionState = .idle
        pausedState = nil
        currentRoundIndex = 0
        resetCoachCalloutSchedule()
        resetDisplay()
    }

    func updateWakeLockForCurrentState() {
        if isRunning {
            screenWakeLockService.enable()
        } else {
            screenWakeLockService.disable()
        }
    }

    func disableWakeLock() {
        screenWakeLockService.disable()
    }

    private func beginWorkRound() {
        guard workout.rounds.indices.contains(currentRoundIndex) else {
            finishWorkout()
            return
        }

        sessionState = .work
        let roundDuration = max(Int(workout.roundDuration), 1)
        secondsRemaining = roundDuration
        elapsedRoundSeconds = 0

        let round = workout.rounds[currentRoundIndex]
        coachCalloutSchedule = coachCalloutScheduleBuilder.buildCoachCalloutSchedule(
            for: round,
            duration: roundDuration
        )
        spokenCoachCalloutIDs.removeAll()

        let roundIntro = coachCalloutSchedule.first { $0.type == .roundIntro }
        let roundIntroText = roundIntro?.text ?? round.calloutText

        if let roundIntro {
            spokenCoachCalloutIDs.insert(roundIntro.id)
        }

        currentInstruction = roundIntroText
        announceRound("Round \(currentRoundNumber). \(roundIntroText).")
        runTimer()
    }

    private func beginRest() {
        guard currentRoundIndex < workout.rounds.count - 1 else {
            finishWorkout()
            return
        }

        sessionState = .rest
        resetCoachCalloutSchedule()
        secondsRemaining = max(Int(workout.restDuration), 1)
        currentInstruction = "Rest"
        announceRest()
        runTimer()
    }

    private func finishWorkout() {
        stopTimer()
        cancelPendingAnnouncement()
        coachSpeechService.stop()
        screenWakeLockService.disable()
        resetCoachCalloutSchedule()
        sessionState = .finished
        currentInstruction = "Workout Complete"
        secondsRemaining = 0
        announceWorkoutComplete()
    }

    private func runTimer() {
        stopTimer()
        timerTask = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(1))
                guard !Task.isCancelled else { return }
                self?.tick()
            }
        }
    }

    private func tick() {
        guard isRunning else { return }

        if secondsRemaining > 0 {
            secondsRemaining -= 1
        }

        if sessionState == .work {
            elapsedRoundSeconds += 1
            speakDueCoachCalloutIfNeeded()
        }

        guard secondsRemaining <= 0 else { return }

        switch sessionState {
        case .work:
            beginRest()
        case .rest:
            currentRoundIndex += 1
            beginWorkRound()
        case .idle, .paused, .finished:
            break
        }
    }

    private func resetDisplay() {
        secondsRemaining = Int(workout.roundDuration)
        currentInstruction = workout.rounds.first?.calloutText ?? "Ready"
    }

    private func speakDueCoachCalloutIfNeeded() {
        let finalQuietBuffer = CoachCalloutScheduleBuilder.finalQuietBuffer(for: max(Int(workout.roundDuration), 1))
        guard sessionState == .work, secondsRemaining > finalQuietBuffer else { return }

        for event in coachCalloutSchedule where !spokenCoachCalloutIDs.contains(event.id) && event.fireTimeSeconds <= elapsedRoundSeconds {
            spokenCoachCalloutIDs.insert(event.id)

            guard event.type != .roundIntro else { continue }
            guard elapsedRoundSeconds - event.fireTimeSeconds <= 1 else { continue }

            if coachSpeechService.speakIfIdle(event.text) {
                currentInstruction = event.text
            }

            return
        }
    }

    private func resetCoachCalloutSchedule() {
        coachCalloutSchedule = []
        spokenCoachCalloutIDs.removeAll()
        elapsedRoundSeconds = 0
    }

    private func stopTimer() {
        timerTask?.cancel()
        timerTask = nil
    }

    private func announceRound(_ phrase: String) {
        cancelPendingAnnouncement()
        coachSpeechService.stop()

        announcementTask = Task { [weak self] in
            guard let self else { return }
            let speechDelay = audioCueService.playRoundStartBell()
            await sleepAfterBell(for: speechDelay)
            guard !Task.isCancelled, sessionState == .work else { return }
            coachSpeechService.speak(phrase)
        }
    }

    private func announceRest() {
        cancelPendingAnnouncement()
        coachSpeechService.stop()

        announcementTask = Task { [weak self] in
            guard let self else { return }
            let speechDelay = audioCueService.playRoundEndBell()
            await sleepAfterBell(for: speechDelay)
            guard !Task.isCancelled, sessionState == .rest else { return }
            coachSpeechService.speak("Rest.")
        }
    }

    private func announceWorkoutComplete() {
        cancelPendingAnnouncement()
        coachSpeechService.stop()

        announcementTask = Task { [weak self] in
            guard let self else { return }
            let speechDelay = audioCueService.playWorkoutCompleteBell()
            await sleepAfterBell(for: speechDelay)
            guard !Task.isCancelled, sessionState == .finished else { return }
            coachSpeechService.speak("Workout complete.")
        }
    }

    private func sleepAfterBell(for seconds: TimeInterval) async {
        guard seconds > 0 else { return }
        try? await Task.sleep(for: .milliseconds(Int(seconds * 1_000)))
    }

    private func cancelPendingAnnouncement() {
        announcementTask?.cancel()
        announcementTask = nil
        audioCueService.stop()
    }
}
