import Foundation

struct Exercise: Identifiable, Codable, Hashable {
    let id: String
    var name: String
    var muscleGroups: [MuscleGroup]
    var sets: Int
    var reps: Int
    var restSeconds: Int
    var description: String
    var videoURL: URL?

    enum CodingKeys: String, CodingKey {
        case id, name, sets, reps, description
        case muscleGroups = "muscle_groups"
        case restSeconds = "rest_seconds"
        case videoURL = "video_url"
    }
}

enum MuscleGroup: String, Codable, CaseIterable, Identifiable, Hashable {
    case chest, back, shoulders, biceps, triceps, legs, glutes, core

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .chest: return "Brust"
        case .back: return "Rücken"
        case .shoulders: return "Schultern"
        case .biceps: return "Bizeps"
        case .triceps: return "Trizeps"
        case .legs: return "Beine"
        case .glutes: return "Gesäß"
        case .core: return "Rumpf"
        }
    }
}
