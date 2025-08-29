//
//  Models.swift
//  triza
//
//  Created by Дмитрий Алиев on 26.08.2025.
//

import Foundation

// MARK: - Exercise Model
struct Exercise: Identifiable, Codable {
    let id = UUID()
    var name: String
    var category: ExerciseCategory
    var exerciseType: ExerciseType
    var isCustom: Bool = false
    
    enum ExerciseType: String, CaseIterable, Codable {
        case repsAndWeight = "repsAndWeight" // С повторениями и весом
        case timeOnly = "timeOnly" // Только время (бег, планка и т.д.)
        
        var displayName: String {
            switch self {
            case .repsAndWeight: return "Повторения и вес"
            case .timeOnly: return "Время выполнения"
            }
        }
    }
    
    enum ExerciseCategory: String, CaseIterable, Codable {
        case chest = "Грудь"
        case back = "Спина"
        case legs = "Ноги"
        case shoulders = "Плечи"
        case arms = "Руки"
        case core = "Пресс"
        case cardio = "Кардио"
        
        var icon: String {
            switch self {
            case .chest: return "heart.fill"
            case .back: return "figure.strengthtraining.traditional"
            case .legs: return "figure.walk"
            case .shoulders: return "figure.arms.open"
            case .arms: return "figure.strengthtraining.functional"
            case .core: return "figure.core.training"
            case .cardio: return "heart.circle.fill"
            }
        }
    }
}

// MARK: - Set Model
struct ExerciseSet: Identifiable, Codable {
    let id = UUID()
    var targetReps: Int
    var targetWeight: Int
    var targetTime: Int // Время в секундах
    var actualReps: Int?
    var actualWeight: Int?
    var actualTime: Int? // Время в секундах
    var isCompleted: Bool = false
    var notes: String = ""
    
    // Вычисляемое свойство для форматированного времени
    var formattedTargetTime: String {
        let minutes = targetTime / 60
        let seconds = targetTime % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
    
    var formattedActualTime: String {
        guard let actualTime = actualTime else { return "0:00" }
        let minutes = actualTime / 60
        let seconds = actualTime % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
}

// MARK: - Workout Exercise Model
struct WorkoutExercise: Identifiable, Codable {
    let id = UUID()
    var exercise: Exercise
    var sets: [ExerciseSet]
    var notes: String = ""
}

// MARK: - Workout Model
struct Workout: Identifiable, Codable {
    var id = UUID()
    var name: String
    var exercises: [WorkoutExercise]
    var date: Date
    var startTime: Date?
    var endTime: Date?
    var isActive: Bool = false
    var notes: String = ""
    
    var duration: TimeInterval? {
        guard let start = startTime, let end = endTime else { return nil }
        return end.timeIntervalSince(start)
    }
    
    var formattedDuration: String {
        guard let duration = duration else { return "~45 мин" }
        let minutes = Int(duration / 60)
        return "\(minutes) мин"
    }
}

// MARK: - Export/Import Structures
// Структура для экспорта/импорта тренировки (без ID и временных меток)
struct WorkoutExport: Codable {
    let name: String
    let exercises: [WorkoutExerciseExport]
    
    init(from workout: Workout) {
        self.name = workout.name
        self.exercises = workout.exercises.map { WorkoutExerciseExport(from: $0) }
    }
    
    func toWorkout() -> Workout {
        return Workout(
            name: name,
            exercises: exercises.map { $0.toWorkoutExercise() },
            date: Date()
        )
    }
}

struct WorkoutExerciseExport: Codable {
    let exerciseName: String
    let exerciseCategory: Exercise.ExerciseCategory
    let exerciseType: Exercise.ExerciseType
    let sets: [ExerciseSetExport]
    
    init(from workoutExercise: WorkoutExercise) {
        self.exerciseName = workoutExercise.exercise.name
        self.exerciseCategory = workoutExercise.exercise.category
        self.exerciseType = workoutExercise.exercise.exerciseType
        self.sets = workoutExercise.sets.map { ExerciseSetExport(from: $0) }
    }
    
    func toWorkoutExercise() -> WorkoutExercise {
        let exercise = Exercise(
            name: exerciseName,
            category: exerciseCategory,
            exerciseType: exerciseType
        )
        return WorkoutExercise(
            exercise: exercise,
            sets: sets.map { $0.toExerciseSet() }
        )
    }
}

struct ExerciseSetExport: Codable {
    let targetReps: Int
    let targetWeight: Int
    let targetTime: Int
    
    init(from exerciseSet: ExerciseSet) {
        self.targetReps = exerciseSet.targetReps
        self.targetWeight = exerciseSet.targetWeight
        self.targetTime = exerciseSet.targetTime
    }
    
    func toExerciseSet() -> ExerciseSet {
        return ExerciseSet(
            targetReps: targetReps,
            targetWeight: targetWeight,
            targetTime: targetTime
        )
    }
}
