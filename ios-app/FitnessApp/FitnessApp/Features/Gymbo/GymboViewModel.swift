import Foundation
import Observation

private let greetingContent =
    "Hey, ich bin Gymbo 💪 — dein persönlicher Coach. Frag mich nach deinem Plan, plane Trainings für die Woche oder logge eine Übung."

@Observable
@MainActor
final class GymboViewModel {
    var messages: [ChatMessage]
    var draft: String = ""
    var isSending: Bool = false
    var error: Error?

    private let apiClient: APIClientProtocol
    private let store: ChatStore

    init(
        apiClient: APIClientProtocol = AppEnvironment.shared.apiClient,
        store: ChatStore = .shared
    ) {
        self.apiClient = apiClient
        self.store = store

        let restored = store.load()
        if restored.isEmpty {
            self.messages = [ChatMessage(role: .assistant, content: greetingContent)]
        } else {
            self.messages = restored
        }
    }

    func send() async {
        let text = draft.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty, !isSending else { return }
        draft = ""
        let userMsg = ChatMessage(role: .user, content: text)
        messages.append(userMsg)
        persist()
        isSending = true
        defer { isSending = false }

        do {
            // Letzte 10 Turns als Kontext mitsenden
            let history = Array(messages.dropLast().suffix(10))
            let response = try await apiClient.chatWithGymbo(message: text, history: history)
            messages.append(ChatMessage(role: .assistant, content: response.reply))
        } catch {
            self.error = error
            messages.append(
                ChatMessage(
                    role: .assistant,
                    content: "Da ist was schiefgelaufen: \(error.localizedDescription)"
                )
            )
        }
        persist()
    }

    func reset() {
        messages = [ChatMessage(role: .assistant, content: "Frische Session — was steht heute an?")]
        store.clear()
        persist()
    }

    private func persist() {
        store.save(messages)
    }
}
