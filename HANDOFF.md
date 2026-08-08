# État du projet

Projet structuré et généré via [XcodeGen](https://github.com/yonaskolb/XcodeGen) : `Commits.xcodeproj`
existe, target app `Commits` + target extension `CommitsWidgetExtension`, deployment target
**iOS 26**.

## État actuel

- 3 affichages : heatmap, répartition par dépôt, barres quotidiennes (`Representation`).
- 7 palettes, chacune avec une version sombre **et** une version claire (`Palette` → `ThemePair`).
  Le widget lit `@Environment(\.colorScheme)` et bascule tout seul.
- Le choix affichage + palette se fait par `AppIntentConfiguration` : appui long sur le widget →
  « Modifier le widget ». Aucune recompilation nécessaire pour changer de style.
- Données : GraphQL `contributionsCollection` sur 30 jours glissants.
- App Group `group.fr.lonejyc.commits` déclaré dans les entitlements des deux targets
  (`Commits/Commits.entitlements`, `CommitsWidgetExtension/CommitsWidgetExtension.entitlements`)
  et utilisé par `Shared/AppConfig.swift`.

## Étapes restantes

1. **Ouvrir et compiler.** `xcodegen generate` (si besoin) puis ouvrir `Commits.xcodeproj`.
   Assigner ton Team de signature sur les deux targets.
2. **Vérifier l'App Group et le Keychain Sharing.** Sur les deux targets (Signing & Capabilities) :
   App Groups → `group.fr.lonejyc.commits` coché, Keychain Sharing → groupe
   `group.fr.lonejyc.commits` présent. Si tu changes l'identifiant, le reporter dans
   `Shared/AppConfig.swift` et dans `project.yml` (quatre occurrences : App Group ×2,
   keychain-access-groups ×2), puis relancer `xcodegen generate`.
3. **Icônes.** `Assets.xcassets/AppIcon.appiconset` est vide (placeholder XcodeGen) dans les
   deux targets — ajouter une image 1024×1024.
4. **Tester les 14 combinaisons** dans les previews : 3 affichages × small/medium, en
   `.environment(\.colorScheme, .dark)` puis `.light`. Vérifier qu'aucun contenu ne déborde :
   la zone utile est 155×155 pt en small et 329×155 pt en medium sur iPhone 15/16.
5. **Renseigner le token.** Lancer l'app, saisir pseudo + PAT GitHub (scope `read:user`,
   plus `repo` pour les dépôts privés), appuyer sur « Enregistrer et tester ».

## Points de compilation à surveiller

- `AppEnum` exige `static var caseDisplayRepresentations` — présent, mais Xcode 26 peut
  demander `static let` selon la version du SDK.
- Le `@main` doit être unique dans l'extension (`CommitsWidget.swift`).
- Si l'extension ne trouve pas `Representation` / `Palette`, vérifier la target membership
  de `CommitsWidgetExtension/Theme.swift` dans `project.yml` (`sources:`).

## Ce qui reste à écrire

1. **Rafraîchissement.** La politique est `.after(30 min)`. iOS limite le nombre de
   rafraîchissements ; vérifier le comportement réel sur device et ajuster.

## Fait

- **Token dans le Keychain.** `Shared/KeychainService.swift` — item partagé via la capability
  Keychain Sharing (`keychain-access-groups` dans `project.yml`, groupe
  `$(AppIdentifierPrefix)group.fr.lonejyc.commits`). `AppConfig.token` passe par le Keychain,
  plus par UserDefaults.
- **Cache local.** `Shared/CommitCache.swift` écrit le dernier `CommitStats` en JSON dans le
  conteneur du App Group après chaque requête réussie (`GitHubService.fetchLast30Days`). Le
  widget (`CommitsWidgetExtension/CommitsWidget.swift`) l'utilise en repli si la requête échoue,
  au lieu de retomber direct sur le placeholder.
- **Gestion d'erreur visible.** Point rouge discret en haut à droite du widget quand
  `entry.error != nil` (overlay dans `CommitsWidgetEntryView`).
- **Répartition par dépôt.** `GitHubService` interroge aussi
  `commitContributionsByRepository(maxRepositories: 6)` dans la même requête GraphQL, fusionné
  dans `CommitStats.repos`.
