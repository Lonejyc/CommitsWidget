import Foundation

enum AppConfig {
    /// Doit être identique dans les capabilities de l'app et de l'extension.
    static let appGroup = "group.fr.lonejyc.commits"

    static var defaults: UserDefaults {
        UserDefaults(suiteName: appGroup) ?? .standard
    }

    /// Stocké dans le Keychain partagé (App Group), pas dans UserDefaults.
    static var token: String {
        get { KeychainService.load() }
        set { KeychainService.save(newValue) }
    }

    static var login: String {
        get { defaults.string(forKey: "gh_login") ?? "" }
        set { defaults.set(newValue, forKey: "gh_login") }
    }

    /// Objectif mensuel, utilisé par les designs "anneau".
    static var goal: Int {
        get { max(1, defaults.integer(forKey: "gh_goal") == 0 ? 200 : defaults.integer(forKey: "gh_goal")) }
        set { defaults.set(newValue, forKey: "gh_goal") }
    }
}
