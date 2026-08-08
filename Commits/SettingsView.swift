import SwiftUI
import WidgetKit

struct SettingsView: View {
    @State private var login = AppConfig.login
    @State private var token = AppConfig.token
    @State private var goal = String(AppConfig.goal)
    @State private var status: String?
    @State private var stats: CommitStats?

    var body: some View {
        NavigationStack {
            Form {
                Section("Compte GitHub") {
                    TextField("pseudo", text: $login)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                    SecureField("personal access token", text: $token)
                    TextField("objectif mensuel", text: $goal)
                        .keyboardType(.numberPad)
                }

                Section {
                    Button("Enregistrer et tester") { save() }
                    if let status { Text(status).font(.footnote).foregroundStyle(.secondary) }
                }

                if let stats {
                    Section("30 derniers jours") {
                        LabeledContent("Commits", value: "\(stats.total)")
                        LabeledContent("Série en cours", value: "\(stats.streak) jours")
                        LabeledContent("Meilleur jour", value: "\(stats.best)")
                    }
                }

                Section {
                    Text("Le token doit avoir le scope read:user (et repo pour compter les dépôts privés).")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("Commits")
        }
    }

    private func save() {
        AppConfig.login = login.trimmingCharacters(in: .whitespaces)
        AppConfig.token = token.trimmingCharacters(in: .whitespaces)
        AppConfig.goal = Int(goal) ?? 200
        status = "Vérification…"
        Task {
            do {
                let s = try await GitHubService.shared.fetchLast30Days()
                stats = s
                status = "OK — \(s.total) commits sur 30 jours."
                WidgetCenter.shared.reloadAllTimelines()
            } catch {
                status = error.localizedDescription
            }
        }
    }
}
