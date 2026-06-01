import Foundation

struct Workout: Identifiable, Codable, Hashable {
    let id: String
    var name: String
    var description: String
    var exerciseIds: [String]

    enum CodingKeys: String, CodingKey {
        case id, name, description
        case exerciseIds = "exercise_ids"
    }
}
