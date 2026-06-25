import Foundation

struct WorkoutRound: Identifiable, Hashable {
    let id: UUID
    var orderIndex: Int
    var focusLabel: String?
    var customCallout: String?
    var techniques: [Technique]

    init(
        id: UUID = UUID(),
        orderIndex: Int = 0,
        focusLabel: String? = nil,
        customCallout: String? = nil,
        techniques: [Technique]
    ) {
        self.id = id
        self.orderIndex = orderIndex
        self.focusLabel = focusLabel
        self.customCallout = customCallout
        self.techniques = techniques
    }

    var calloutText: String {
        if let customCallout = customCallout?.trimmingCharacters(in: .whitespacesAndNewlines),
           !customCallout.isEmpty {
            return customCallout
        }

        guard !techniques.isEmpty else { return "Freestyle" }
        return techniques.map(\.name).joined(separator: ", ")
    }

    func duplicated(orderIndex: Int) -> WorkoutRound {
        WorkoutRound(
            orderIndex: orderIndex,
            focusLabel: focusLabel,
            customCallout: customCallout,
            techniques: techniques
        )
    }
}
