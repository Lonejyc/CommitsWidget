import SwiftUI
import WidgetKit

// MARK: - Aiguillage

struct WidgetBody: View {
    let stats: CommitStats
    let theme: Theme
    let representation: Representation
    let family: WidgetFamily

    private var isSmall: Bool { family == .systemSmall }

    var body: some View {
        switch representation {
        case .heatmap: HeatmapCard(stats: stats, theme: theme, small: isSmall)
        case .repos:   ReposCard(stats: stats, theme: theme, small: isSmall)
        case .bars:    BarsCard(stats: stats, theme: theme, small: isSmall)
        }
    }
}

// MARK: - Briques

struct Caption: View {
    let text: String
    let color: Color
    var size: CGFloat = 10
    var body: some View {
        Text(text)
            .font(.system(size: size, weight: .semibold, design: .monospaced))
            .kerning(0.6)
            .foregroundStyle(color)
    }
}

struct Heatmap: View {
    let stats: CommitStats
    let theme: Theme
    let columns: Int
    let spacing: CGFloat
    let radius: CGFloat

    var body: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: spacing), count: columns),
                  spacing: spacing) {
            ForEach(stats.days) { day in
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .fill(stats.level(day.count).map { theme.scale[$0] } ?? theme.empty)
                    .aspectRatio(1, contentMode: .fit)
            }
        }
    }
}

struct DayBars: View {
    let stats: CommitStats
    let theme: Theme
    let height: CGFloat
    var spacing: CGFloat = 2
    var radius: CGFloat = 2

    var body: some View {
        HStack(alignment: .bottom, spacing: spacing) {
            ForEach(stats.days) { day in
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .fill(day.count == 0 ? theme.empty : theme.scale[max(stats.level(day.count) ?? 1, 1)])
                    .frame(height: max(2, CGFloat(day.count) / CGFloat(stats.best) * height))
            }
        }
        .frame(height: height, alignment: .bottom)
    }
}

struct TotalHeader: View {
    let stats: CommitStats
    let theme: Theme
    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Text("\(stats.total)")
                .font(.system(size: 26, weight: .bold))
                .foregroundStyle(theme.foreground)
            Caption(text: "COMMITS · 30 JOURS", color: theme.dim)
            Spacer(minLength: 8)
            Text("série \(stats.streak)j")
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(theme.dim)
                .fixedSize()
        }
    }
}

// MARK: - Heatmap

struct HeatmapCard: View {
    let stats: CommitStats
    let theme: Theme
    let small: Bool

    var body: some View {
        if small {
            VStack(alignment: .leading, spacing: 0) {
                HStack(alignment: .firstTextBaseline) {
                    Caption(text: "30 JOURS", color: theme.dim)
                    Spacer()
                    Text("\(stats.total)")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundStyle(theme.foreground)
                }
                Spacer(minLength: 8)
                Heatmap(stats: stats, theme: theme, columns: 7, spacing: 4, radius: 3)
                Spacer(minLength: 8)
                HStack {
                    Text("\(stats.average, specifier: "%.1f")/jour")
                    Spacer()
                    Text("série \(stats.streak)j")
                }
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(theme.dim)
            }
        } else {
            VStack(alignment: .leading, spacing: 12) {
                TotalHeader(stats: stats, theme: theme)
                Heatmap(stats: stats, theme: theme, columns: 10, spacing: 7, radius: 6)
            }
        }
    }
}

// MARK: - Barres

struct BarsCard: View {
    let stats: CommitStats
    let theme: Theme
    let small: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if small {
                Text("\(stats.total)")
                    .font(.system(size: 30, weight: .bold))
                    .foregroundStyle(theme.foreground)
                Caption(text: "COMMITS / 30J", color: theme.dim)
            } else {
                TotalHeader(stats: stats, theme: theme)
            }
            Spacer(minLength: 10)
            DayBars(stats: stats, theme: theme,
                    height: small ? 64 : 78,
                    spacing: small ? 1.5 : 3,
                    radius: small ? 1.5 : 3)
        }
    }
}

// MARK: - Dépôts

struct ReposCard: View {
    let stats: CommitStats
    let theme: Theme
    let small: Bool

    private var repos: [RepoCount] { Array(stats.repos.prefix(4)) }
    private var maxCount: Int { max(repos.map(\.count).max() ?? 1, 1) }

    private func color(_ i: Int) -> Color { theme.scale[max(0, 4 - i)] }

    var body: some View {
        if small {
            VStack(alignment: .leading, spacing: 0) {
                HStack(alignment: .firstTextBaseline) {
                    Text("\(stats.total)")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundStyle(theme.foreground)
                    Spacer()
                    Caption(text: "\(repos.count) DÉPÔTS", color: theme.dim, size: 9)
                }
                Spacer(minLength: 8)
                GeometryReader { geo in
                    HStack(spacing: 2) {
                        ForEach(Array(repos.enumerated()), id: \.element.id) { i, r in
                            color(i).frame(width: geo.size.width * CGFloat(r.count) / CGFloat(max(stats.repos.reduce(0) { $0 + $1.count }, 1)))
                        }
                    }
                    .clipShape(Capsule())
                }
                .frame(height: 8)
                Spacer(minLength: 8)
                VStack(alignment: .leading, spacing: 6) {
                    ForEach(Array(repos.enumerated()), id: \.element.id) { i, r in
                        HStack(spacing: 6) {
                            RoundedRectangle(cornerRadius: 2).fill(color(i)).frame(width: 7, height: 7)
                            Text(r.name).lineLimit(1).foregroundStyle(theme.foreground)
                            Spacer()
                            Text("\(r.count)")
                                .font(.system(size: 10.5, weight: .semibold, design: .monospaced))
                                .foregroundStyle(theme.dim)
                        }
                        .font(.system(size: 10.5, weight: .medium))
                    }
                }
            }
        } else {
            VStack(alignment: .leading, spacing: 9) {
                TotalHeader(stats: stats, theme: theme)
                Spacer(minLength: 0)
                ForEach(Array(repos.enumerated()), id: \.element.id) { i, r in
                    HStack(spacing: 10) {
                        Text(r.name)
                            .font(.system(size: 12, weight: .medium))
                            .lineLimit(1)
                            .foregroundStyle(theme.foreground)
                            .frame(width: 108, alignment: .leading)
                        GeometryReader { geo in
                            ZStack(alignment: .leading) {
                                Capsule().fill(theme.empty)
                                Capsule().fill(color(i))
                                    .frame(width: geo.size.width * CGFloat(r.count) / CGFloat(maxCount))
                            }
                        }
                        .frame(height: 11)
                        Text("\(r.count)")
                            .font(.system(size: 12, weight: .semibold, design: .monospaced))
                            .foregroundStyle(theme.dim)
                            .frame(width: 22, alignment: .trailing)
                    }
                }
            }
        }
    }
}
