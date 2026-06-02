import SwiftUI

struct SettingsView: View {
    @State private var viewModel = SettingsViewModel()

    var body: some View {
        NavigationStack {
            Form {
                Section("Backend") {
                    Toggle("Mock-Modus (kein Backend)", isOn: $viewModel.useMockAPI)
                    TextField("API URL", text: $viewModel.apiBaseURL)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                    SecureField("API Key", text: $viewModel.apiKey)
                }

                Section("Hinweis") {
                    Text("Änderungen werden beim nächsten App-Start aktiv.")
                        .font(AppTypography.caption)
                        .foregroundStyle(.secondary)
                }

                Section("Benachrichtigungen") {
                    if viewModel.notificationsRequested {
                        Label("Bereits angefragt", systemImage: "checkmark.circle.fill")
                            .foregroundStyle(AppColors.success)
                    } else {
                        Button("Push-Berechtigung anfragen") {
                            Task { await viewModel.requestNotificationsPermission() }
                        }
                    }
                }

                Section("Aktueller Modus") {
                    HStack {
                        Text("API")
                        Spacer()
                        Text(AppEnvironment.shared.isUsingMockAPI ? "Mock" : "Live")
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .navigationTitle("Einstellungen")
            .screenBackground()
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Speichern") { viewModel.save() }
                }
            }
        }
    }
}

#Preview {
    SettingsView()
}
