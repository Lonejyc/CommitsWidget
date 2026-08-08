import SwiftUI
import AppIntents

/// Une variante visuelle = un fond + une échelle de 5 couleurs.
struct Theme {
    var background: Color
    var foreground: Color
    var dim: Color
    var empty: Color
    var scale: [Color]          // 5 niveaux, du plus faible au plus fort
    var accent: Color { scale[4] }

    static func hex(_ s: String) -> Color {
        var v: UInt64 = 0
        Scanner(string: s.replacingOccurrences(of: "#", with: "")).scanHexInt64(&v)
        return Color(.sRGB,
                     red: Double((v >> 16) & 0xff) / 255,
                     green: Double((v >> 8) & 0xff) / 255,
                     blue: Double(v & 0xff) / 255)
    }
}

/// Un couple sombre / clair : le widget bascule tout seul avec le système.
struct ThemePair {
    var dark: Theme
    var light: Theme
    func resolve(_ scheme: ColorScheme) -> Theme { scheme == .dark ? dark : light }
}

/// Palettes proposées, sélectionnables depuis l'écran d'accueil (appui long → Modifier le widget).
enum Palette: String, AppEnum, CaseIterable {
    case githubGreen, amber, indigo, hotPink, green, purple, neutral

    static var typeDisplayRepresentation: TypeDisplayRepresentation { "Palette" }
    static var caseDisplayRepresentations: [Palette: DisplayRepresentation] = [
        .githubGreen: "Vert GitHub",
        .amber: "Ambre terminal",
        .indigo: "Indigo nuit",
        .hotPink: "Rose vif",
        .green: "Vert",
        .purple: "Violet",
        .neutral: "Neutre (noir / blanc)"
    ]

    var pair: ThemePair {
        let h = Theme.hex
        switch self {
        case .githubGreen:
            return ThemePair(
                dark: Theme(background: h("#0d1117"), foreground: h("#f0f2f5"), dim: h("#8b949e"), empty: h("#21262d"),
                            scale: [h("#0e4429"), h("#006d32"), h("#26a641"), h("#39d353"), h("#7ef29d")]),
                light: Theme(background: h("#ffffff"), foreground: h("#1f2328"), dim: h("#6e7781"), empty: h("#ebedf0"),
                             scale: [h("#9be9a8"), h("#40c463"), h("#30a14e"), h("#216e39"), h("#0e4429")]))
        case .amber:
            return ThemePair(
                dark: Theme(background: h("#0a0a0a"), foreground: h("#f5efe4"), dim: h("#8a8271"), empty: h("#241f16"),
                            scale: [h("#5c4310"), h("#8a6714"), h("#c08f1c"), h("#e6b23c"), h("#ffd479")]),
                light: Theme(background: h("#fdf6e8"), foreground: h("#2e2410"), dim: h("#8a7a55"), empty: h("#f2e6cc"),
                             scale: [h("#f5dfa8"), h("#e8c268"), h("#d2a02c"), h("#a87716"), h("#6b4a0c")]))
        case .indigo:
            return ThemePair(
                dark: Theme(background: h("#0f1024"), foreground: h("#eceaff"), dim: h("#8e8ab5"), empty: h("#1e2044"),
                            scale: [h("#2d2f7a"), h("#4142ad"), h("#5f5ee0"), h("#8b86ff"), h("#b6b1ff")]),
                light: Theme(background: h("#f0f0fc"), foreground: h("#141539"), dim: h("#6f6d99"), empty: h("#e0e0f5"),
                             scale: [h("#c9c8f7"), h("#a3a1ee"), h("#7a78e0"), h("#4f4dc0"), h("#2d2f7a")]))
        case .hotPink:
            return ThemePair(
                dark: Theme(background: h("#2a0217"), foreground: h("#fde7f1"), dim: h("#b4778f"), empty: h("#440726"),
                            scale: [h("#7d0546"), h("#a5055f"), h("#cb0868"), h("#f50a80"), h("#fb55a4")]),
                light: Theme(background: h("#fce4ef"), foreground: h("#5e0433"), dim: h("#a3607f"), empty: h("#f7d0e2"),
                             scale: [h("#fbc2dd"), h("#fb9dcc"), h("#f97bb9"), h("#f7379a"), h("#cb0868")]))
        case .green:
            return ThemePair(
                dark: Theme(background: h("#02180f"), foreground: h("#e6fbf0"), dim: h("#79a892"), empty: h("#0a2c1d"),
                            scale: [h("#065f38"), h("#088a4e"), h("#0ab868"), h("#12e086"), h("#6bf0b4")]),
                light: Theme(background: h("#e6f7ee"), foreground: h("#06331f"), dim: h("#5f8a74"), empty: h("#d5efe1"),
                             scale: [h("#c2ecd7"), h("#8fdfb8"), h("#4ecb92"), h("#159f65"), h("#06663f")]))
        case .purple:
            return ThemePair(
                dark: Theme(background: h("#17032a"), foreground: h("#f2e8fd"), dim: h("#9b83b5"), empty: h("#2a0b45"),
                            scale: [h("#4a0b8a"), h("#6415b5"), h("#8228e0"), h("#a457f5"), h("#c795fb")]),
                light: Theme(background: h("#f3e9fd"), foreground: h("#2b0850"), dim: h("#7a5f99"), empty: h("#e7d7fa"),
                             scale: [h("#e0cbfa"), h("#c9a5f5"), h("#ab74ec"), h("#8228e0"), h("#4a0b8a")]))
        case .neutral:
            return ThemePair(
                dark: Theme(background: h("#000000"), foreground: h("#f5f5f5"), dim: h("#8a8a8a"), empty: h("#1c1c1c"),
                            scale: [h("#3d3d3d"), h("#5c5c5c"), h("#8a8a8a"), h("#c2c2c2"), h("#ffffff")]),
                light: Theme(background: h("#ffffff"), foreground: h("#1a1a1a"), dim: h("#8a8a8a"), empty: h("#eeeeee"),
                             scale: [h("#d6d6d6"), h("#adadad"), h("#7d7d7d"), h("#4d4d4d"), h("#1a1a1a")]))
        }
    }
}

/// Représentation des données.
enum Representation: String, AppEnum, CaseIterable {
    case heatmap, repos, bars

    static var typeDisplayRepresentation: TypeDisplayRepresentation { "Affichage" }
    static var caseDisplayRepresentations: [Representation: DisplayRepresentation] = [
        .heatmap: "Heatmap",
        .repos: "Répartition par dépôt",
        .bars: "Barres quotidiennes"
    ]
}
