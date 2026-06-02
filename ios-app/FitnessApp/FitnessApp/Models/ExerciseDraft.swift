import Foundation

/// Eingabe-Struktur für das Erstellen oder Bearbeiten einer Übung.
struct ExerciseDraft: Codable {
    var name: String
    var sets: Int
    var reps: Int
    var restSeconds: Int
    var defaultWeightKg: Double?
    var description: String
    var imageURL: URL?
    var videoURL: URL?
    var machine: String?
    var aids: [String]
    var muscleGroups: [MuscleGroup]

    enum CodingKeys: String, CodingKey {
        case name, sets, reps, description, machine, aids
        case restSeconds = "rest_seconds"
        case defaultWeightKg = "default_weight_kg"
        case imageURL = "image_url"
        case videoURL = "video_url"
        case muscleGroups = "muscle_groups"
    }

    init(
        name: String = "",
        sets: Int = 3,
        reps: Int = 10,
        restSeconds: Int = 90,
        defaultWeightKg: Double? = nil,
        description: String = "",
        imageURL: URL? = nil,
        videoURL: URL? = nil,
        machine: String? = nil,
        aids: [String] = [],
        muscleGroups: [MuscleGroup] = []
    ) {
        self.name = name
        self.sets = sets
        self.reps = reps
        self.restSeconds = restSeconds
        self.defaultWeightKg = defaultWeightKg
        self.description = description
        self.imageURL = imageURL
        self.videoURL = videoURL
        self.machine = machine
        self.aids = aids
        self.muscleGroups = muscleGroups
    }

    init(from exercise: Exercise) {
        self.init(
            name: exercise.name,
            sets: exercise.sets,
            reps: exercise.reps,
            restSeconds: exercise.restSeconds,
            defaultWeightKg: exercise.defaultWeightKg,
            description: exercise.description,
            imageURL: exercise.imageURL,
            videoURL: exercise.videoURL,
            machine: exercise.machine,
            aids: exercise.aids,
            muscleGroups: exercise.muscleGroups
        )
    }
}

struct TrainingDayDraft: Codable {
    var date: Date
    var name: String
    var sourceWorkoutID: String?
    var exercises: [ScheduledExercise]
    var notes: String

    enum CodingKeys: String, CodingKey {
        case date, name, exercises, notes
        case sourceWorkoutID = "source_workout_id"
    }
}

struct TrainingDayUpdate: Codable {
    var name: String?
    var exercises: [ScheduledExercise]?
    var notes: String?
    var completed: Bool?
}
