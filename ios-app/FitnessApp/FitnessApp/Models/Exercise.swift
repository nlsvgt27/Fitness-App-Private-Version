import Foundation

struct Exercise: Identifiable, Codable, Hashable {
    let id: String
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
        case id, name, sets, reps, description, machine, aids
        case restSeconds = "rest_seconds"
        case defaultWeightKg = "default_weight_kg"
        case imageURL = "image_url"
        case videoURL = "video_url"
        case muscleGroups = "muscle_groups"
    }

    init(
        id: String,
        name: String,
        sets: Int,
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
        self.id = id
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

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try c.decode(String.self, forKey: .id)
        self.name = try c.decode(String.self, forKey: .name)
        self.sets = try c.decode(Int.self, forKey: .sets)
        self.reps = try c.decodeIfPresent(Int.self, forKey: .reps) ?? 10
        self.restSeconds = try c.decodeIfPresent(Int.self, forKey: .restSeconds) ?? 90
        self.defaultWeightKg = try c.decodeIfPresent(Double.self, forKey: .defaultWeightKg)
        self.description = try c.decodeIfPresent(String.self, forKey: .description) ?? ""
        self.imageURL = try c.decodeIfPresent(URL.self, forKey: .imageURL)
        self.videoURL = try c.decodeIfPresent(URL.self, forKey: .videoURL)
        self.machine = try c.decodeIfPresent(String.self, forKey: .machine)
        self.aids = try c.decodeIfPresent([String].self, forKey: .aids) ?? []
        self.muscleGroups = try c.decodeIfPresent([MuscleGroup].self, forKey: .muscleGroups) ?? []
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
