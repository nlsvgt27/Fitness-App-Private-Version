import Foundation

enum MockData {
    static let benchPress = Exercise(
        id: "mock-e1",
        name: "Bankdrücken",
        muscleGroups: [.chest, .triceps],
        sets: 4,
        reps: 8,
        restSeconds: 120,
        description: "Klassisches Brust-Grundübung mit Langhantel.",
        videoURL: nil
    )

    static let shoulderPress = Exercise(
        id: "mock-e2",
        name: "Schulterdrücken",
        muscleGroups: [.shoulders, .triceps],
        sets: 4,
        reps: 10,
        restSeconds: 90,
        description: "Schulterdrücken mit Kurzhanteln.",
        videoURL: nil
    )

    static let pullUp = Exercise(
        id: "mock-e3",
        name: "Klimmzüge",
        muscleGroups: [.back, .biceps],
        sets: 4,
        reps: 8,
        restSeconds: 120,
        description: "Klimmzüge breit gegriffen.",
        videoURL: nil
    )

    static let squat = Exercise(
        id: "mock-e4",
        name: "Kniebeugen",
        muscleGroups: [.legs, .glutes],
        sets: 5,
        reps: 5,
        restSeconds: 180,
        description: "Tiefe Kniebeuge mit Langhantel.",
        videoURL: nil
    )

    static let exercises: [Exercise] = [benchPress, shoulderPress, pullUp, squat]

    static let pushWorkout = Workout(
        id: "mock-w1",
        name: "Push Day",
        description: "Drückende Übungen für Brust, Schultern, Trizeps.",
        exerciseIds: [benchPress.id, shoulderPress.id]
    )

    static let pullWorkout = Workout(
        id: "mock-w2",
        name: "Pull Day",
        description: "Ziehende Übungen für Rücken und Bizeps.",
        exerciseIds: [pullUp.id]
    )

    static let legsWorkout = Workout(
        id: "mock-w3",
        name: "Legs Day",
        description: "Beine und Gesäß.",
        exerciseIds: [squat.id]
    )

    static let workouts: [Workout] = [pushWorkout, pullWorkout, legsWorkout]

    static let plans: [FitnessPlan] = [
        FitnessPlan(
            id: "mock-p1",
            name: "Push/Pull/Legs",
            goal: .muscleGain,
            daysPerWeek: 6,
            workoutIds: workouts.map(\.id)
        ),
        FitnessPlan(
            id: "mock-p2",
            name: "Ganzkörper 3x",
            goal: .strength,
            daysPerWeek: 3,
            workoutIds: [pushWorkout.id]
        )
    ]

    static let progress: [ProgressEntry] = [
        ProgressEntry(
            id: "mock-pe1",
            workoutId: pushWorkout.id,
            date: Date().addingTimeInterval(-86_400),
            durationMinutes: 65,
            exerciseLogs: [
                ExerciseLog(
                    exerciseId: benchPress.id,
                    sets: [
                        SetLog(reps: 8, weightKg: 80, completed: true),
                        SetLog(reps: 8, weightKg: 80, completed: true),
                        SetLog(reps: 7, weightKg: 80, completed: true),
                        SetLog(reps: 6, weightKg: 80, completed: true)
                    ]
                )
            ],
            notes: "Lief gut."
        ),
        ProgressEntry(
            id: "mock-pe2",
            workoutId: legsWorkout.id,
            date: Date().addingTimeInterval(-3 * 86_400),
            durationMinutes: 72,
            exerciseLogs: [
                ExerciseLog(
                    exerciseId: squat.id,
                    sets: [
                        SetLog(reps: 5, weightKg: 120, completed: true),
                        SetLog(reps: 5, weightKg: 120, completed: true),
                        SetLog(reps: 5, weightKg: 120, completed: true)
                    ]
                )
            ],
            notes: ""
        )
    ]

    static let stats = ProgressStats(
        totalWorkouts: 2,
        totalDurationMinutes: 137,
        totalVolumeKg: 80 * (8 + 8 + 7 + 6) + 120 * (5 + 5 + 5),
        workoutsLast7Days: 2,
        workoutsLast30Days: 2
    )
}
