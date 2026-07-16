import SwiftUI

struct SettingsView: View {
    var settings = FaceSettings()
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Section("Hora") {
                    Toggle("Formato 24 h", isOn: settings.$use24h)
                    Toggle("Parpadeo de los dos puntos", isOn: settings.$blinkColon)
                }

                Section("Complicaciones del LCD") {
                    Picker("Slot central", selection: settings.$slotCenter) {
                        ForEach(SlotContent.allCases.filter { $0 != .date }) {
                            Text($0.label).tag($0)
                        }
                    }
                    Picker("Slot derecho", selection: settings.$slotRight) {
                        ForEach(SlotContent.allCases.filter { $0 != .day }) {
                            Text($0.label).tag($0)
                        }
                    }
                    Picker("Idioma de los días", selection: settings.$dayLanguage) {
                        ForEach(DayLanguage.allCases) { Text($0.label).tag($0) }
                    }
                    Stepper(value: settings.$tz2Offset, in: -12...14) {
                        Text("2ª zona: UTC\(settings.tz2Offset >= 0 ? "+" : "")\(settings.tz2Offset)")
                    }
                }

                Section("Iconos") {
                    Toggle("Señal horaria", isOn: settings.$showSignal)
                    Toggle("Campana de alarma", isOn: settings.$showBell)
                }

                Section {
                    Text("Toca la carátula para la luz. Mantén pulsado para volver aquí.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("Ajustes")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Listo") { dismiss() }
                }
            }
        }
    }
}

#Preview {
    SettingsView()
}
