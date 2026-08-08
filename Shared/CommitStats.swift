import Foundation

struct DayCount: Identifiable, Codable, Hashable {
    var date: Date
    var count: Int
    var id: Date { date }
}

struct RepoCount: Identifiable, Codable, Hashable {
    var name: String
    var count: Int
    var id: String { name }
}

struct CommitStats: Codable, Hashable {
    var days: [DayCount]          // 30 jours, du plus ancien au plus récent
    var updated: Date
    var repos: [RepoCount] = []   // rempli par GitHubService.fetchTopRepos()

    var total: Int { days.reduce(0) { $0 + $1.count } }
    var best: Int { max(days.map(\.count).max() ?? 0, 1) }
    var average: Double { Double(total) / Double(max(days.count, 1)) }

    var streak: Int {
        var n = 0
        for d in days.reversed() {
            if d.count > 0 { n += 1 } else { break }
        }
        return n
    }

    /// Niveau 0…4 façon heatmap GitHub (nil = jour vide).
    func level(_ c: Int) -> Int? {
        guard c > 0 else { return nil }
        switch c {
        case 1...2: return 0
        case 3...5: return 1
        case 6...8: return 2
        case 9...11: return 3
        default: return 4
        }
    }

    static let placeholder: CommitStats = {
        let counts = [0,3,1,5,8,2,0,4,7,12,6,3,0,0,2,9,14,5,3,1,0,6,11,8,4,2,0,7,13,5]
        let cal = Calendar.current
        let today = cal.startOfDay(for: Date())
        let days = counts.enumerated().map { i, c in
            DayCount(date: cal.date(byAdding: .day, value: i - 29, to: today)!, count: c)
        }
        return CommitStats(days: days, updated: Date(), repos: [
            RepoCount(name: "tissot/api", count: 58),
            RepoCount(name: "tissot/app-ios", count: 41),
            RepoCount(name: "tissot/site", count: 24),
            RepoCount(name: "perso/dotfiles", count: 12)
        ])
    }()
}
