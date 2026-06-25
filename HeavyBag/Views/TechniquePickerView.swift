import SwiftUI

struct TechniquePickerView: View {
    @Binding var selectedTechniques: [Technique]

    var body: some View {
        List {
            selectedSection

            ForEach(TechniqueCategory.allCases) { category in
                categorySection(category)
            }
        }
        .toolbar {
            EditButton()
        }
    }

    @ViewBuilder
    private var selectedSection: some View {
        if !selectedTechniques.isEmpty {
            Section("Selected") {
                ForEach(selectedTechniques) { technique in
                    selectedTechniqueRow(technique)
                }
                .onMove(perform: moveSelectedTechniques)
                .onDelete(perform: deleteSelectedTechniques)
            }
        }
    }

    private func categorySection(_ category: TechniqueCategory) -> some View {
        Section(category.rawValue) {
            ForEach(TechniqueLibrary.techniques(in: category)) { technique in
                techniqueButton(technique)
            }
        }
    }

    private func selectedTechniqueRow(_ technique: Technique) -> some View {
        HStack {
            Text(technique.name)
            Spacer()
            Button {
                remove(technique)
            } label: {
                Image(systemName: "minus.circle.fill")
                    .foregroundStyle(.red)
            }
            .buttonStyle(.borderless)
        }
    }

    private func techniqueButton(_ technique: Technique) -> some View {
        Button {
            toggle(technique)
        } label: {
            HStack {
                Text(technique.name)
                    .foregroundStyle(.primary)
                Spacer()
                if selectedTechniques.contains(technique) {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(Color.accentColor)
                }
            }
        }
    }

    private func toggle(_ technique: Technique) {
        if selectedTechniques.contains(technique) {
            remove(technique)
        } else {
            selectedTechniques.append(technique)
        }
    }

    private func remove(_ technique: Technique) {
        selectedTechniques.removeAll { $0 == technique }
    }

    private func moveSelectedTechniques(from source: IndexSet, to destination: Int) {
        selectedTechniques.move(fromOffsets: source, toOffset: destination)
    }

    private func deleteSelectedTechniques(at offsets: IndexSet) {
        selectedTechniques.remove(atOffsets: offsets)
    }
}
