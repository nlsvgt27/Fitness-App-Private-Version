import Foundation

final class LiveAPIClient: APIClientProtocol {
    private let baseURL: URL
    private let apiKey: String
    private let session: URLSession
    private let decoder: JSONDecoder
    private let encoder: JSONEncoder

    init(baseURL: URL, apiKey: String, session: URLSession = .shared) {
        self.baseURL = baseURL
        self.apiKey = apiKey
        self.session = session

        self.decoder = DateCoders.makeJSONDecoder()
        self.encoder = DateCoders.makeJSONEncoder()
    }

    // MARK: - Request Helpers

    private func buildURL(_ endpoint: APIEndpoint) throws -> URL {
        var components = URLComponents(url: baseURL.appendingPathComponent(endpoint.path), resolvingAgainstBaseURL: false)
        let items = endpoint.queryItems
        if !items.isEmpty {
            components?.queryItems = items
        }
        guard let url = components?.url else { throw NetworkError.invalidURL }
        return url
    }

    private func send<T: Decodable>(
        _ endpoint: APIEndpoint,
        method: String = "GET",
        body: Data? = nil
    ) async throws -> T {
        let url = try buildURL(endpoint)
        var request = URLRequest(url: url)
        request.httpMethod = method
        request.setValue(apiKey, forHTTPHeaderField: "X-API-Key")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = body

        let (data, response): (Data, URLResponse)
        do {
            (data, response) = try await session.data(for: request)
        } catch {
            throw NetworkError.transport(error)
        }

        guard let http = response as? HTTPURLResponse else { throw NetworkError.invalidResponse }
        guard (200..<300).contains(http.statusCode) else {
            let detail = String(data: data, encoding: .utf8)
            throw NetworkError.httpStatus(http.statusCode, detail)
        }

        do {
            return try decoder.decode(T.self, from: data)
        } catch {
            throw NetworkError.decodingFailed(error)
        }
    }

    private func sendVoid(
        _ endpoint: APIEndpoint,
        method: String,
        body: Data? = nil
    ) async throws {
        let url = try buildURL(endpoint)
        var request = URLRequest(url: url)
        request.httpMethod = method
        request.setValue(apiKey, forHTTPHeaderField: "X-API-Key")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = body

        let (data, response): (Data, URLResponse)
        do {
            (data, response) = try await session.data(for: request)
        } catch {
            throw NetworkError.transport(error)
        }

        guard let http = response as? HTTPURLResponse else { throw NetworkError.invalidResponse }
        guard (200..<300).contains(http.statusCode) else {
            throw NetworkError.httpStatus(http.statusCode, String(data: data, encoding: .utf8))
        }
    }

    // MARK: - Plans

    func fetchPlans() async throws -> [FitnessPlan] {
        try await send(.plans)
    }

    func fetchPlan(id: String) async throws -> FitnessPlan {
        try await send(.plan(id: id))
    }

    func createPlan(name: String, goal: TrainingGoal, daysPerWeek: Int, workoutIds: [String]) async throws -> FitnessPlan {
        let body: [String: Any] = [
            "name": name,
            "goal": goal.rawValue,
            "days_per_week": daysPerWeek,
            "workout_ids": workoutIds
        ]
        let data = try JSONSerialization.data(withJSONObject: body)
        return try await send(.plans, method: "POST", body: data)
    }

    func deletePlan(id: String) async throws {
        try await sendVoid(.plan(id: id), method: "DELETE")
    }

    // MARK: - Workouts

    func fetchWorkouts() async throws -> [Workout] {
        try await send(.workouts)
    }

    func fetchWorkout(id: String) async throws -> Workout {
        try await send(.workout(id: id))
    }

    func createWorkout(name: String, description: String, exerciseIds: [String]) async throws -> Workout {
        let body: [String: Any] = [
            "name": name,
            "description": description,
            "exercise_ids": exerciseIds
        ]
        let data = try JSONSerialization.data(withJSONObject: body)
        return try await send(.workouts, method: "POST", body: data)
    }

    func updateWorkout(id: String, name: String, description: String, exerciseIds: [String]) async throws -> Workout {
        let body: [String: Any] = [
            "name": name,
            "description": description,
            "exercise_ids": exerciseIds
        ]
        let data = try JSONSerialization.data(withJSONObject: body)
        return try await send(.workout(id: id), method: "PUT", body: data)
    }

    func deleteWorkout(id: String) async throws {
        try await sendVoid(.workout(id: id), method: "DELETE")
    }

    // MARK: - Exercises

    func fetchExercises(muscleGroup: MuscleGroup?) async throws -> [Exercise] {
        try await send(.exercises(muscleGroup: muscleGroup))
    }

    func fetchExercise(id: String) async throws -> Exercise {
        try await send(.exercise(id: id))
    }

    func createExercise(_ exercise: ExerciseDraft) async throws -> Exercise {
        let data = try encoder.encode(exercise)
        return try await send(.exercises(muscleGroup: nil), method: "POST", body: data)
    }

    func updateExercise(id: String, _ exercise: ExerciseDraft) async throws -> Exercise {
        let data = try encoder.encode(exercise)
        return try await send(.exercise(id: id), method: "PUT", body: data)
    }

    func deleteExercise(id: String) async throws {
        try await sendVoid(.exercise(id: id), method: "DELETE")
    }

    // MARK: - TrainingDays

    func fetchTrainingDays(weekStart: Date?) async throws -> [TrainingDay] {
        try await send(.trainingDays(weekStart: weekStart))
    }

    func fetchTrainingDay(id: String) async throws -> TrainingDay {
        try await send(.trainingDay(id: id))
    }

    func createTrainingDay(_ day: TrainingDayDraft) async throws -> TrainingDay {
        let data = try encoder.encode(day)
        return try await send(.trainingDays(weekStart: nil), method: "POST", body: data)
    }

    func scheduleWorkout(workoutId: String, date: Date) async throws -> TrainingDay {
        try await send(.trainingDayFromWorkout(workoutId: workoutId, date: date), method: "POST")
    }

    func updateTrainingDay(id: String, _ patch: TrainingDayUpdate) async throws -> TrainingDay {
        let data = try encoder.encode(patch)
        return try await send(.trainingDay(id: id), method: "PUT", body: data)
    }

    func deleteTrainingDay(id: String) async throws {
        try await sendVoid(.trainingDay(id: id), method: "DELETE")
    }

    // MARK: - Progress

    func fetchProgress(workoutId: String?, limit: Int) async throws -> [ProgressEntry] {
        try await send(.progress(workoutId: workoutId, limit: limit))
    }

    func createProgress(_ entry: ProgressEntry) async throws -> ProgressEntry {
        let data = try encoder.encode(entry)
        return try await send(.progress(workoutId: nil, limit: 30), method: "POST", body: data)
    }

    func fetchProgressStats() async throws -> ProgressStats {
        try await send(.progressStats)
    }

    // MARK: - Notifications

    func registerDeviceToken(_ token: String) async throws {
        let body: [String: Any] = ["device_token": token, "user_label": "default"]
        let data = try JSONSerialization.data(withJSONObject: body)
        try await sendVoid(.registerDevice, method: "POST", body: data)
    }

    // MARK: - Chat (Gymbo)

    func chatWithGymbo(message: String, history: [ChatMessage]) async throws -> ChatBackendResponse {
        let historyPayload = history
            .filter { $0.role == .user || $0.role == .assistant }
            .map { ["role": $0.role.rawValue, "content": $0.content] }
        let body: [String: Any] = ["message": message, "history": historyPayload]
        let data = try JSONSerialization.data(withJSONObject: body)
        return try await send(.chat, method: "POST", body: data)
    }
}
