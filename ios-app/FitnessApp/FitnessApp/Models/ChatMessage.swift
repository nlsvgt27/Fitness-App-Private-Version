import Foundation

enum ChatRole: String, Codable {
    case user
    case assistant
    case system
}

struct ChatMessage: Identifiable, Hashable, Codable {
    let id: UUID
    let role: ChatRole
    let content: String
    let timestamp: Date

    init(id: UUID = UUID(), role: ChatRole, content: String, timestamp: Date = .now) {
        self.id = id
        self.role = role
        self.content = content
        self.timestamp = timestamp
    }
}

/// API-Antwortformat von /api/v1/chat
struct ChatBackendResponse: Codable {
    let reply: String
    let toolCalls: [ToolCallTrace]

    enum CodingKeys: String, CodingKey {
        case reply
        case toolCalls = "tool_calls"
    }
}

struct ToolCallTrace: Codable, Hashable {
    let name: String
}
