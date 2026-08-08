import Foundation

/// Dernier `CommitStats` réussi, écrit dans le conteneur du App Group.
/// Sert de repli quand la requête réseau échoue (au lieu du placeholder).
enum CommitCache {
    private static let fileName = "last-stats.json"

    private static var fileURL: URL? {
        FileManager.default
            .containerURL(forSecurityApplicationGroupIdentifier: AppConfig.appGroup)?
            .appendingPathComponent(fileName)
    }

    static func save(_ stats: CommitStats) {
        guard let url = fileURL, let data = try? JSONEncoder().encode(stats) else { return }
        try? data.write(to: url, options: .atomic)
    }

    static func load() -> CommitStats? {
        guard let url = fileURL, let data = try? Data(contentsOf: url) else { return nil }
        return try? JSONDecoder().decode(CommitStats.self, from: data)
    }
}
