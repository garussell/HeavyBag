import Foundation

enum TechniqueLibrary {
    static let all: [Technique] = [
        Technique(name: "Jab", category: .punches),
        Technique(name: "Cross", category: .punches),
        Technique(name: "Lead Hook", category: .punches),
        Technique(name: "Rear Hook", category: .punches),
        Technique(name: "Lead Uppercut", category: .punches),
        Technique(name: "Rear Uppercut", category: .punches),

        Technique(name: "Lead Teep", category: .kicks),
        Technique(name: "Rear Teep", category: .kicks),
        Technique(name: "Low Kick", category: .kicks),
        Technique(name: "Body Kick", category: .kicks),
        Technique(name: "Head Kick", category: .kicks),
        Technique(name: "Knee", category: .kicks),

        Technique(name: "Lead Elbow", category: .elbows),
        Technique(name: "Rear Elbow", category: .elbows),
        Technique(name: "Horizontal Elbow", category: .elbows),
        Technique(name: "Upward Elbow", category: .elbows),

        Technique(name: "Slip Left", category: .defense),
        Technique(name: "Slip Right", category: .defense),
        Technique(name: "Roll", category: .defense),
        Technique(name: "Block", category: .defense),
        Technique(name: "Check Kick", category: .defense),

        Technique(name: "Step Left", category: .movement),
        Technique(name: "Step Right", category: .movement),
        Technique(name: "Circle Left", category: .movement),
        Technique(name: "Circle Right", category: .movement),
        Technique(name: "Pivot", category: .movement),
        Technique(name: "Reset", category: .movement)
    ]

    static func techniques(in category: TechniqueCategory) -> [Technique] {
        all.filter { $0.category == category }
    }

    static func named(_ names: [String]) -> [Technique] {
        names.compactMap { name in
            all.first { $0.name == name }
        }
    }
}
