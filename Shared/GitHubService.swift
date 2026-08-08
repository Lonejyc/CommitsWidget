import Foundation

enum GitHubError: LocalizedError {
    case missingCredentials, badResponse(Int), decoding

    var errorDescription: String? {
        switch self {
        case .missingCredentials: return "Token ou pseudo GitHub manquant."
        case .badResponse(let c): return "GitHub a répondu \(c)."
        case .decoding: return "Réponse GitHub illisible."
        }
    }
}

struct GitHubService {
    static let shared = GitHubService()

    /// 30 jours glissants de contributions (jour J-29 → aujourd'hui).
    func fetchLast30Days() async throws -> CommitStats {
        let token = AppConfig.token, login = AppConfig.login
        guard !token.isEmpty, !login.isEmpty else { throw GitHubError.missingCredentials }

        let cal = Calendar.current
        let today = cal.startOfDay(for: Date())
        let from = cal.date(byAdding: .day, value: -29, to: today)!
        let iso = ISO8601DateFormatter()

        let query = """
        query($login: String!, $from: DateTime!, $to: DateTime!) {
          user(login: $login) {
            contributionsCollection(from: $from, to: $to) {
              contributionCalendar {
                weeks { contributionDays { date contributionCount } }
              }
              commitContributionsByRepository(maxRepositories: 6) {
                repository { nameWithOwner }
                contributions { totalCount }
              }
            }
          }
        }
        """

        var req = URLRequest(url: URL(string: "https://api.github.com/graphql")!)
        req.httpMethod = "POST"
        req.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.httpBody = try JSONSerialization.data(withJSONObject: [
            "query": query,
            "variables": [
                "login": login,
                "from": iso.string(from: from),
                "to": iso.string(from: Date())
            ]
        ])

        let (data, resp) = try await URLSession.shared.data(for: req)
        guard let http = resp as? HTTPURLResponse, http.statusCode == 200 else {
            throw GitHubError.badResponse((resp as? HTTPURLResponse)?.statusCode ?? -1)
        }

        struct Root: Decodable {
            struct D: Decodable { let user: U? }
            struct U: Decodable { let contributionsCollection: C }
            struct C: Decodable {
                let contributionCalendar: Cal
                let commitContributionsByRepository: [RepoContrib]
            }
            struct Cal: Decodable { let weeks: [W] }
            struct W: Decodable { let contributionDays: [Day] }
            struct Day: Decodable { let date: String; let contributionCount: Int }
            struct RepoContrib: Decodable {
                let repository: Repo
                let contributions: Contributions
            }
            struct Repo: Decodable { let nameWithOwner: String }
            struct Contributions: Decodable { let totalCount: Int }
            let data: D?
        }

        guard let collection = try? JSONDecoder().decode(Root.self, from: data).data?.user?
            .contributionsCollection else { throw GitHubError.decoding }

        let df = DateFormatter()
        df.calendar = cal
        df.dateFormat = "yyyy-MM-dd"

        var byDay: [Date: Int] = [:]
        for w in collection.contributionCalendar.weeks {
            for d in w.contributionDays {
                if let date = df.date(from: d.date) { byDay[cal.startOfDay(for: date)] = d.contributionCount }
            }
        }

        let days = (0..<30).map { i -> DayCount in
            let date = cal.date(byAdding: .day, value: i - 29, to: today)!
            return DayCount(date: date, count: byDay[date] ?? 0)
        }

        let repos = collection.commitContributionsByRepository
            .map { RepoCount(name: $0.repository.nameWithOwner, count: $0.contributions.totalCount) }
            .sorted { $0.count > $1.count }

        let stats = CommitStats(days: days, updated: Date(), repos: repos)
        CommitCache.save(stats)
        return stats
    }
}
