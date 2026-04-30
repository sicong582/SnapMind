import SwiftUI

struct SettingsView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        NavigationStack {
            Form {
                Section("Scanning") {
                    Toggle("Auto-scan on launch", isOn: Binding(
                        get: { model.autoScanEnabled },
                        set: { model.autoScanEnabled = $0 }
                    ))
                    Stepper(value: Binding(
                        get: { model.scanBatchLimit },
                        set: { model.scanBatchLimit = $0 }
                    ), in: 20...300, step: 20) {
                        Text("Batch limit: \(model.scanBatchLimit)")
                    }
                }

                Section("About") {
                    Text("SnapMind MVP — on-device OCR + heuristics. Connect Notion/Evernote OAuth in a future build; use Share → Notion for now.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .scrollContentBackground(.hidden)
            .background(SnapMindStyle.background)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("Settings")
                        .font(SnapMindStyle.serif(20))
                        .foregroundStyle(SnapMindStyle.royalBlue)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}
