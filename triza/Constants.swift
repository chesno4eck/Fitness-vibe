//
//  Constants.swift
//  triza
//
//  Created by Дмитрий Алиев on 26.08.2025.
//

import Foundation
import SwiftUI

// MARK: - App Constants
struct AppConstants {
    static let appName = "Triza"
    static let appVersion = "1.0.0"
    
    // UI Constants
    struct UI {
        static let cornerRadius: CGFloat = 12
        static let padding: CGFloat = 16
        static let smallPadding: CGFloat = 8
        static let largePadding: CGFloat = 24
        
        static let shadowRadius: CGFloat = 2
        static let shadowOpacity: Double = 0.1
        
        static let animationDuration: Double = 0.3
    }
    
    // Exercise Constants
    struct Exercise {
        static let maxSets = 10
        static let maxReps = 50
        static let maxWeight: Int = 500
        static let maxTime: Int = 3600 // 1 час в секундах
        static let defaultSets = 4
        static let defaultReps = 6
        static let defaultWeight: Int = 50
        static let defaultTime: Int = 300 // 5 минут в секундах
    }
    
    // Workout Constants
    struct Workout {
        static let maxExercises = 20
        static let maxNameLength = 50
    }
    
    // Storage Keys
    struct StorageKeys {
        static let customExercises = "customExercises"
        static let workouts = "workouts"
        static let createdWorkouts = "createdWorkouts"
        static let userPreferences = "userPreferences"
    }
}

// MARK: - Localization Keys
struct LocalizationKeys {
    struct Common {
        static let cancel = "Отмена"
        static let save = "Сохранить"
        static let delete = "Удалить"
        static let edit = "Редактировать"
        static let add = "Добавить"
        static let create = "Создать"
        static let start = "Запустить"
        static let finish = "Завершить"
        static let complete = "Завершить"
    }
    
    struct Exercise {
        static let exercises = "Упражнения"
        static let newExercise = "Новое упражнение"
        static let exerciseName = "Название упражнения"
        static let category = "Категория"
        static let custom = "Пользовательское"
        static let addExercise = "Добавить упражнение"
    }
    
    struct Workout {
        static let workouts = "Тренировки"
        static let newWorkout = "Новая тренировка"
        static let workoutName = "Название тренировки"
        static let activeWorkout = "Тренировка"
        static let noActiveWorkout = "Нет активной тренировки"
        static let createWorkout = "Создать тренировку"
        static let startWorkout = "Запустить тренировку"
        static let finishWorkout = "Завершить тренировку"
        static let progress = "Прогресс"
        static let sets = "подходов"
        static let reps = "повторений"
        static let weight = "вес"
    }
    
    struct Set {
        static let setCompletion = "Завершение подхода"
        static let actualResults = "Фактические результаты"
        static let targetIndicators = "Целевые показатели"
        static let reps = "Повторения"
        static let weight = "Вес (кг)"
        static let target = "Цель"
        static let completed = "Выполнено"
    }
}
