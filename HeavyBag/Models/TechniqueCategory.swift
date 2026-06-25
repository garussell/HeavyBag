import Foundation

enum TechniqueCategory: String, CaseIterable, Identifiable {
    case punches = "Punches"
    case kicks = "Kicks"
    case elbows = "Elbows"
    case defense = "Defense"
    case movement = "Movement"

    var id: String { rawValue }
}
