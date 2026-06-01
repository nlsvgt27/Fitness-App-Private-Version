import Foundation

enum APIEndpoint {
    case plans
    case plan(id: String)
    case workouts
    case workout(id: String)
    case exercises(muscleGroup: MuscleGroup?)
    case exercise(id: String)
    case progress(workoutId: String?, limit: Int)
    case progressStats
    case registerDevice
    case mediaUpload

    var path: String {
        switch self {
        case .plans: return "/api/v1/plans"
        case .plan(let id): return "/api/v1/plans/\(id)"
        case .workouts: return "/api/v1/workouts"
        case .workout(let id): return "/api/v1/workouts/\(id)"
        case .exercises: return "/api/v1/exercises"
        case .exercise(let id): return "/api/v1/exercises/\(id)"
        case .progress: return "/api/v1/progress"
        case .progressStats: return "/api/v1/progress/stats"
        case .registerDevice: return "/api/v1/notifications/register"
        case .mediaUpload: return "/api/v1/media/upload"
        }
    }

    var queryItems: [URLQueryItem] {
        switch self {
        case .exercises(let group):
            guard let group else { return [] }
            return [URLQueryItem(name: "muscle_group", value: group.rawValue)]
        case .progress(let workoutId, let limit):
            var items = [URLQueryItem(name: "limit", value: String(limit))]
            if let workoutId { items.append(URLQueryItem(name: "workout_id", value: workoutId)) }
            return items
        default:
            return []
        }
    }
}
