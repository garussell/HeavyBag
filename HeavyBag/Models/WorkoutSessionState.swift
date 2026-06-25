import Foundation

enum WorkoutSessionState: String {
    case idle = "Ready"
    case work = "Work"
    case rest = "Rest"
    case paused = "Paused"
    case finished = "Finished"
}
