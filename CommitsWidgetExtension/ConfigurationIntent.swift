import AppIntents
import WidgetKit

/// Configuration exposée dans "Modifier le widget" (appui long sur le widget).
struct CommitsConfiguration: WidgetConfigurationIntent {
    static var title: LocalizedStringResource = "Commits"
    static var description = IntentDescription("Choisis l'affichage et la palette du widget.")

    @Parameter(title: "Affichage", default: .heatmap)
    var representation: Representation

    @Parameter(title: "Palette", default: .githubGreen)
    var palette: Palette

    init() {}
    init(representation: Representation, palette: Palette) {
        self.representation = representation
        self.palette = palette
    }
}
