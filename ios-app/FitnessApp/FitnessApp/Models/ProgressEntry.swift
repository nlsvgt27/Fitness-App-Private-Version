import Foundation

struct ProgressEntry: Identifiable, Codable, Hashable {
    let id: String
    let workoutId: String
    var date: Date
    var durationMinutes: Int
    var exerciseLogs: [ExerciseLog]
    var notes: String

    enum CodingKeys: String, CodingKey {
        case id, date, notes
        case workoutId = "workout_id"
        case durationMinutes = "duration_minutes"
        case exerciseLogs = "exercise_logs"
    }
}

struct ExerciseLog: Codable, Hashable {
    let exerciseId: String
    var sets: [SetLog]

    enum CodingKeys: String, CodingKey {
        case sets
        case exerciseId = "exercise_id"
    }
}

struct SetLog: Codable, Hashable {
    var reps: Int
    var weightKg: Double
    var completed: Bool

    enum CodingKeys: String, CodingKey {
        case reps, completed
        case weightKg = "weight_kg"
    }
}

struct ProgressStats: Codable, Hashable {
    let totalWorkouts: Int
    let totalDurationMinutes: Int
    let totalVolumeKg: Double
    let workoutsLast7Days: Int
    let workoutsLast30Days: Int

    enum CodingKeys: String, CodingKey {
        case totalWorkouts = "total_workouts"
        case totalDurationMinutes = "total_duration_minutes"
        case totalVolumeKg = "total_volume_kg"
        case workoutsLast7Days = "workouts_last_7_days"
        case workoutsLast30Days = "workouts_last_30_days"
    }
}
