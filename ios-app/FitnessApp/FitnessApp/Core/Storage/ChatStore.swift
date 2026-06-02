import Foundation

/// Persistiert den Gymbo-Chat-Verlauf auf der Disk (UserDefaults).
/// Nachrichten älter als `maxAgeDays` werden beim Laden verworfen.
final class ChatStore {
    static let shared = ChatStore()

    private let defaults: UserDefaults
    private let key = "fitness.gymbo.chat.history"
    private let encoder: JSONEncoder
    private let decoder: JSONDecoder

    /// Aufbewahrungsdauer in Tagen. Vollständige Konversationen (User + Antworten)
    /// bleiben mindestens diesen Zeitraum erhalten.
    let maxAgeDays: Int

    /// Hard-Cap, damit das UserDefaults-Blob nicht unbegrenzt wächst.
    let maxMessages: Int

    init(
        defaults: UserDefaults = .standard,
        maxAgeDays: Int = 7,
        maxMessages: Int = 500
    ) {
        self.defaults = defaults
        self.maxAgeDays = maxAgeDays
        self.maxMessages = maxMessages

        let enc = JSONEncoder()
        enc.dateEncodingStrategy = .iso8601
        self.encoder = enc

        let dec = JSONDecoder()
        dec.dateDecodingStrategy = .iso8601
        self.decoder = dec
    }

    func load() -> [ChatMessage] {
        guard let data = defaults.data(forKey: key) else { return [] }
        guard let stored = try? decoder.decode([ChatMessage].self, from: data) else { return [] }
        let cutoff = Date().addingTimeInterval(-Double(maxAgeDays) * 86_400)
        let fresh = stored.filter { $0.timestamp >= cutoff }
        // Schon beim Laden zurückschreiben, falls geprunt wurde
        if fresh.count != stored.count { save(fresh) }
        return fresh
    }

    func save(_ messages: [ChatMessage]) {
        let trimmed: [ChatMessage]
        if messages.count > maxMessages {
            trimmed = Array(messages.suffix(maxMessages))
        } else {
            trimmed = messages
        }
        guard let data = try? encoder.encode(trimmed) else { return }
        defaults.set(data, forKey: key)
    }

    func clear() {
        defaults.removeObject(forKey: key)
    }
}
