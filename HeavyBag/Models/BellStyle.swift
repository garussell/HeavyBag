import Foundation

enum BellStyle: String, CaseIterable, Identifiable {
    case singleBell
    case doubleBell
    case tripleBell
    case digitalBeep
    case gymBeep
    case none

    var id: String {
        rawValue
    }

    var displayName: String {
        switch self {
        case .singleBell:
            "Single Bell"
        case .doubleBell:
            "Double Bell"
        case .tripleBell:
            "Triple Bell"
        case .digitalBeep:
            "Digital Beep"
        case .gymBeep:
            "Gym Beep"
        case .none:
            "None"
        }
    }
}
