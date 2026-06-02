import Foundation

/// Ein konkreter, an einem Datum geplanter Trainingstag im Wochenplaner.
struct TrainingDay: Identifiable, Codable, Hashable {
    let id: String
    var date: Date
    var name: String
    var sourceWorkoutID: String?
    var exercises: [ScheduledExercise]
    var notes: String
    var completed: Bool

    enum CodingKeys: String, CodingKey {
        case id, date, name, exercises, notes, completed
        case sourceWorkoutID = "source_workout_id"
    }

    init(
        id: String = UUID().uuidString,
        date: Date,
        name: String = "",
        sourceWorkoutID: String? = nil,
        exercises: [ScheduledExercise] = [],
        notes: String = "",
        completed: Bool = false
    ) {
        self.id = id
        self.date = date
        self.name = name
        self.sourceWorkoutID = sourceWorkoutID
        self.exercises = exercises
        self.notes = notes
        self.completed = completed
    }
}

struct ScheduledExercise: Identifiable, Codable, Hashable {
    var id: String { exerciseID + "-" + name }
    var exerciseID: String
    var name: String
    var sets: [ScheduledSet]
    var notes: String

    enum CodingKeys: String, CodingKey {
        case name, sets, notes
        case exerciseID = "exercise_id"
    }

    init(exerciseID: String, name: String = "", sets: [ScheduledSet] = [], notes: String = "") {
        self.exerciseID = exerciseID
        self.name = name
        self.sets = sets
        self.notes = notes
    }
}

struct ScheduledSet: Identifiable, Codable, Hashable {
    var id = UUID()
    var reps: Int
    var weightKg: Double
    var completed: Bool

    enum CodingKeys: String, CodingKey {
        case reps, completed
        case weightKg = "weight_kg"
    }

    init(reps: Int, weightKg: Double = 0, completed: Bool = false) {
        self.reps = reps
        self.weightKg = weightKg
        self.completed = completed
    }
}
