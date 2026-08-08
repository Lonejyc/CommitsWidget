# Commits Widget (iOS 26+)

Widget WidgetKit qui affiche tes commits GitHub sur **30 jours glissants**, en taille
carrée (`systemSmall`, 2×2 apps) et rectangle (`systemMedium`, 4×2 apps).

## Structure du projet

```
Commits.xcodeproj          généré par xcodegen (project.yml) — ne pas éditer à la main
project.yml                définition des targets pour xcodegen
Commits/                   target app (SwiftUI)
CommitsWidgetExtension/    target Widget Extension
Shared/                    code partagé (membership app + extension)
```

Le `.xcodeproj` est généré par [XcodeGen](https://github.com/yonaskolb/XcodeGen) à partir de
`project.yml` — après toute modification de `project.yml` ou ajout/suppression de fichier
source, relance :

```
xcodegen generate
```

puis ouvre `Commits.xcodeproj`.

## Mise en place

1. `brew install xcodegen` (si pas déjà fait), puis `xcodegen generate` à la racine du projet.
2. Ouvre `Commits.xcodeproj` dans Xcode.
3. Vérifie l'**App Group** (Signing & Capabilities) sur les DEUX targets : `group.fr.lonejyc.commits`.
   Reporte le tien dans `Shared/AppConfig.swift` et dans `project.yml` si tu le changes.
4. Lance l'app, colle ton **token GitHub** (Personal Access Token classique, scope `read:user`
   — et `repo` si tu veux compter les commits de dépôts privés) et ton pseudo.
5. Ajoute le widget depuis l'écran d'accueil.

## API utilisée

GraphQL `contributionsCollection.contributionCalendar` : renvoie le nombre de contributions
par jour sur l'intervalle demandé. C'est la même source que le carré vert du profil GitHub.
Rafraîchissement toutes les 30 minutes.
