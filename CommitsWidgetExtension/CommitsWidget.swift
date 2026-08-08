import WidgetKit
import SwiftUI

struct Entry: TimelineEntry {
    let date: Date
    let stats: CommitStats
    let config: CommitsConfiguration
    let error: String?
}

struct Provider: AppIntentTimelineProvider {
    func placeholder(in context: Context) -> Entry {
        Entry(date: Date(), stats: .placeholder, config: CommitsConfiguration(), error: nil)
    }

    func snapshot(for config: CommitsConfiguration, in context: Context) async -> Entry {
        Entry(date: Date(), stats: .placeholder, config: config, error: nil)
    }

    func timeline(for config: CommitsConfiguration, in context: Context) async -> Timeline<Entry> {
        var entry: Entry
        do {
            entry = Entry(date: Date(), stats: try await GitHubService.shared.fetchLast30Days(),
                          config: config, error: nil)
        } catch {
            // Repli : dernier CommitStats connu (cache App Group), sinon placeholder de démo.
            entry = Entry(date: Date(), stats: CommitCache.load() ?? .placeholder, config: config,
                          error: error.localizedDescription)
        }
        return Timeline(entries: [entry], policy: .after(Date().addingTimeInterval(30 * 60)))
    }
}

struct CommitsWidgetEntryView: View {
    @Environment(\.widgetFamily) private var family
    @Environment(\.colorScheme) private var scheme      // bascule clair / sombre automatique
    var entry: Entry

    private var theme: Theme { entry.config.palette.pair.resolve(scheme) }

    var body: some View {
        WidgetBody(stats: entry.stats,
                   theme: theme,
                   representation: entry.config.representation,
                   family: family)
            .containerBackground(theme.background, for: .widget)
            .overlay(alignment: .topTrailing) {
                // Point discret : dernière requête en échec, données affichées = cache ou placeholder.
                if entry.error != nil {
                    Circle()
                        .fill(.red)
                        .frame(width: 6, height: 6)
                        .padding(6)
                }
            }
    }
}

@main
struct CommitsWidget: Widget {
    let kind = "CommitsWidget"

    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: kind, intent: CommitsConfiguration.self, provider: Provider()) { entry in
            CommitsWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("Commits")
        .description("Tes commits GitHub sur 30 jours glissants.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

#Preview(as: .systemSmall) { CommitsWidget() } timeline: {
    Entry(date: .now, stats: .placeholder, config: CommitsConfiguration(representation: .heatmap, palette: .hotPink), error: nil)
}

#Preview(as: .systemMedium) { CommitsWidget() } timeline: {
    Entry(date: .now, stats: .placeholder, config: CommitsConfiguration(representation: .repos, palette: .purple), error: nil)
}
