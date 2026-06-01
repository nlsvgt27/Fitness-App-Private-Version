import Foundation

struct FitnessPlan: Identifiable, Codable, Hashable {
    let id: String
    var name: String
    var goal: TrainingGoal
    var daysPerWeek: Int
    var workoutIds: [String]

    enum CodingKeys: String, CodingKey {
        case id, name, goal
        case daysPerWeek = "days_per_week"
        case workoutIds = "workout_ids"
    }
}

enum TrainingGoal: String, Codable, CaseIterable, Identifiable, Hashable {
    case muscleGain = "muscle_gain"
    case fatLoss = "fat_loss"
    case strength
    case endurance

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .muscleGain: return "Muskelaufbau"
        case .fatLoss: return "Fettabbau"
        case .strength: return "Kraft"
        case .endurance: return "Ausdauer"
        }
    }
}
