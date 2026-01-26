import SwiftUI

struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss

    @State private var selectedUnits: Units
    let onSave: (Units) -> Void

    init(units: Units, onSave: @escaping (Units) -> Void) {
        self._selectedUnits = State(initialValue: units)
        self.onSave = onSave
    }

    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Units")) {
                    Picker("Temperature", selection: $selectedUnits) {
                        ForEach(Units.allCases) { u in
                            Text(u == .celsius ? "Celsius (°C)" : "Fahrenheit (°F)").tag(u)
                        }
                    }
                    .pickerStyle(.segmented)
                }

                Section {
                    Text("Tip: Turn off internet to test offline cache mode.")
                        .font(.footnote)
                        .foregroundColor(.secondary)
                }
            }
            .navigationTitle("Settings")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        onSave(selectedUnits)
                        dismiss()
                    }
                }
            }
        }
    }
}
