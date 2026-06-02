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
    case trainingDays(weekStart: Date?)
    case trainingDay(id: String)
    case trainingDayFromWorkout(workoutId: String, date: Date)
    case registerDevice
    case mediaUpload
    case chat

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
        case .trainingDays: return "/api/v1/training-days"
        case .trainingDay(let id): return "/api/v1/training-days/\(id)"
        case .trainingDayFromWorkout: return "/api/v1/training-days/from-workout"
        case .registerDevice: return "/api/v1/notifications/register"
        case .mediaUpload: return "/api/v1/media/upload"
        case .chat: return "/api/v1/chat"
        }
    }

    var queryItems: [URLQueryItem] {
        let isoFormatter = ISO8601DateFormatter()
        switch self {
        case .exercises(let group):
            guard let group else { return [] }
            return [URLQueryItem(name: "muscle_group", value: group.rawValue)]
        case .progress(let workoutId, let limit):
            var items = [URLQueryItem(name: "limit", value: String(limit))]
            if let workoutId { items.append(URLQueryItem(name: "workout_id", value: workoutId)) }
            return items
        case .trainingDays(let weekStart):
            guard let weekStart else { return [] }
            return [URLQueryItem(name: "week_start", value: isoFormatter.string(from: weekStart))]
        case .trainingDayFromWorkout(let workoutId, let date):
            return [
                URLQueryItem(name: "workout_id", value: workoutId),
                URLQueryItem(name: "date", value: isoFormatter.string(from: date))
            ]
        default:
            return []
        }
    }
}
