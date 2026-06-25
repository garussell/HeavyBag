import SwiftUI

struct RoundEditorView: View {
    @Binding var round: WorkoutRound
    let roundNumber: Int

    var body: some View {
        NavigationLink {
            Form {
                Section("Round Focus") {
                    Picker("Focus", selection: focusSelection) {
                        ForEach(Workout.focusOptions, id: \.self) { focus in
                            Text(focus).tag(focus)
                        }
                    }
                }

                Section("Coach Callouts") {
                    TextField("Coach Callout", text: customCalloutText)

                    NavigationLink {
                        TechniquePickerView(selectedTechniques: $round.techniques)
                            .navigationTitle("Round \(roundNumber)")
                    } label: {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Combination")
                            Text(round.calloutText)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
            .navigationTitle("Round \(roundNumber)")
        } label: {
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text("Round \(roundNumber)")
                        .font(.headline)
                    Spacer()
                    if let focusLabel = round.focusLabel {
                        Text(focusLabel)
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.secondary)
                    }
                }

                Text(round.calloutText)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }
            .padding(.vertical, 4)
        }
    }

    private var focusSelection: Binding<String> {
        Binding {
            round.focusLabel ?? "Mixed"
        } set: { newValue in
            round.focusLabel = newValue
        }
    }

    private var customCalloutText: Binding<String> {
        Binding {
            round.customCallout ?? ""
        } set: { newValue in
            let trimmedValue = newValue.trimmingCharacters(in: .whitespacesAndNewlines)
            round.customCallout = trimmedValue.isEmpty ? nil : newValue
        }
    }
}
