import Foundation

enum NetworkError: LocalizedError {
    case invalidURL
    case invalidResponse
    case decodingFailed(Error)
    case httpStatus(Int, String?)
    case transport(Error)

    var errorDescription: String? {
        switch self {
        case .invalidURL: return "Ungültige URL."
        case .invalidResponse: return "Ungültige Antwort vom Server."
        case .decodingFailed(let error): return "Antwort konnte nicht gelesen werden: \(error.localizedDescription)"
        case .httpStatus(let code, let detail):
            if let detail { return "HTTP \(code): \(detail)" }
            return "HTTP \(code)"
        case .transport(let error): return "Verbindung fehlgeschlagen: \(error.localizedDescription)"
        }
    }
}
