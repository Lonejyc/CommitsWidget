import Foundation
import Security

/// Accès Keychain partagé entre l'app et l'extension via le même App Group
/// (capability "Keychain Sharing", groupe `$(AppIdentifierPrefix)group.fr.lonejyc.commits`).
enum KeychainService {
    private static let service = "fr.lonejyc.commits.github-token"

    /// Le préfixe d'équipe (`TEAMID.`) n'est pas connu au moment de la compilation :
    /// on le déduit en lisant l'attribut `kSecAttrAccessGroup` d'un item test.
    private static let accessGroup: String = {
        let probeQuery: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: "team-id-probe",
            kSecReturnAttributes as String: true,
            kSecAttrSynchronizable as String: false
        ]
        var result: AnyObject?
        var status = SecItemCopyMatching(probeQuery as CFDictionary, &result)

        if status == errSecItemNotFound {
            var addQuery = probeQuery
            addQuery[kSecValueData as String] = Data()
            addQuery.removeValue(forKey: kSecReturnAttributes as String)
            SecItemAdd(addQuery as CFDictionary, nil)
            status = SecItemCopyMatching(probeQuery as CFDictionary, &result)
        }

        if status == errSecSuccess,
           let attrs = result as? [String: Any],
           let group = attrs[kSecAttrAccessGroup as String] as? String {
            // group ressemble à "TEAMID.fr.lonejyc.commits" -> on ne garde que le préfixe d'équipe.
            let prefix = group.components(separatedBy: ".").first.map { "\($0)." } ?? ""
            return prefix + AppConfig.appGroup
        }
        return AppConfig.appGroup
    }()

    private static func query(_ extra: [String: Any] = [:]) -> [String: Any] {
        var q: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccessGroup as String: accessGroup
        ]
        q.merge(extra) { _, new in new }
        return q
    }

    static func save(_ value: String) {
        let data = Data(value.utf8)
        var q = query()
        if SecItemCopyMatching(q as CFDictionary, nil) == errSecSuccess {
            SecItemUpdate(q as CFDictionary, [kSecValueData as String: data] as CFDictionary)
        } else {
            q[kSecValueData as String] = data
            q[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlock
            SecItemAdd(q as CFDictionary, nil)
        }
    }

    static func load() -> String {
        var q = query()
        q[kSecReturnData as String] = true
        q[kSecMatchLimit as String] = kSecMatchLimitOne
        var result: AnyObject?
        guard SecItemCopyMatching(q as CFDictionary, &result) == errSecSuccess,
              let data = result as? Data else { return "" }
        return String(data: data, encoding: .utf8) ?? ""
    }

    static func clear() {
        SecItemDelete(query() as CFDictionary)
    }
}
