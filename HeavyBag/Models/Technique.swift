import Foundation

struct Technique: Identifiable, Hashable {
    let id: UUID
    var name: String
    var category: TechniqueCategory

    init(id: UUID = UUID(), name: String, category: TechniqueCategory) {
        self.id = id
        self.name = name
        self.category = category
    }
}
