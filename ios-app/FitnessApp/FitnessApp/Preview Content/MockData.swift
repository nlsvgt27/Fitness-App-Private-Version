import Foundation

enum MockData {
    static let benchPress = Exercise(
        id: "mock-e1",
        name: "Bankdrücken",
        sets: 4,
        reps: 8,
        restSeconds: 120,
        defaultWeightKg: 80,
        description: "Klassisches Brust-Grundübung mit Langhantel.",
        machine: "Flachbank",
        aids: ["Langhantel", "Bankdrücker-Pads"],
        muscleGroups: [.chest, .triceps]
    )

    static let shoulderPress = Exercise(
        id: "mock-e2",
        name: "Schulterdrücken",
        sets: 4,
        reps: 10,
        restSeconds: 90,
        defaultWeightKg: 22.5,
        description: "Schulterdrücken mit Kurzhanteln.",
        aids: ["Dumbbell"],
        muscleGroups: [.shoulders, .triceps]
    )

    static let pullUp = Exercise(
        id: "mock-e3",
        name: "Klimmzüge",
        sets: 4,
        reps: 8,
        restSeconds: 120,
        description: "Klimmzüge breit gegriffen.",
        machine: "Klimmzugstange",
        muscleGroups: [.back, .biceps]
    )

    static let squat = Exercise(
        id: "mock-e4",
        name: "Kniebeugen",
        sets: 5,
        reps: 5,
        restSeconds: 180,
        defaultWeightKg: 120,
        description: "Tiefe Kniebeuge mit Langhantel.",
        machine: "Power Rack",
        aids: ["Langhantel", "Belt"],
        muscleGroups: [.legs, .glutes]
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
        )
    ]

    static let stats = ProgressStats(
        totalWorkouts: 1,
        totalDurationMinutes: 65,
        totalVolumeKg: 0,
        workoutsLast7Days: 1,
        workoutsLast30Days: 1
    )

    // --- TrainingDays für Wochenplaner ---
    static func todayDate(hour: Int = 18) -> Date {
        Calendar.current.date(bySettingHour: hour, minute: 0, second: 0, of: Date()) ?? Date()
    }

    static let trainingDays: [TrainingDay] = [
        TrainingDay(
            id: "mock-td-1",
            date: todayDate(),
            name: "Push Day",
            sourceWorkoutID: pushWorkout.id,
            exercises: [
                ScheduledExercise(
                    exerciseID: benchPress.id,
                    name: benchPress.name,
                    sets: (0..<4).map { _ in ScheduledSet(reps: 8, weightKg: 80) }
                ),
                ScheduledExercise(
                    exerciseID: shoulderPress.id,
                    name: shoulderPress.name,
                    sets: (0..<4).map { _ in ScheduledSet(reps: 10, weightKg: 22.5) }
                )
            ]
        ),
        TrainingDay(
            id: "mock-td-2",
            date: Calendar.current.date(byAdding: .day, value: 2, to: todayDate()) ?? Date(),
            name: "Legs Day",
            sourceWorkoutID: legsWorkout.id,
            exercises: [
                ScheduledExercise(
                    exerciseID: squat.id,
                    name: squat.name,
                    sets: (0..<5).map { _ in ScheduledSet(reps: 5, weightKg: 120) }
                )
            ]
        )
    ]
}
