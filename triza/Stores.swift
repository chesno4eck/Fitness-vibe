//
//  Stores.swift
//  triza
//
//  Created by Дмитрий Алиев on 26.08.2025.
//

import Foundation
import SwiftUI

// MARK: - Exercise Store
class ExerciseStore: ObservableObject {
    @Published var exercises: [Exercise] = []
    
    init() {
        loadDefaultExercises()
        loadCustomExercises()
    }
    
    func loadDefaultExercises() {
        let defaultExercises = [
            // Грудь
            Exercise(name: "Жим лежа", category: .chest, exerciseType: .repsAndWeight),
            Exercise(name: "Жим гантелей", category: .chest, exerciseType: .repsAndWeight),
            Exercise(name: "Разведение гантелей лежа", category: .chest, exerciseType: .repsAndWeight),
            Exercise(name: "Отжимания", category: .chest, exerciseType: .repsAndWeight),
            Exercise(name: "Жим в тренажере", category: .chest, exerciseType: .repsAndWeight),
            
            // Спина
            Exercise(name: "Подтягивания", category: .back, exerciseType: .repsAndWeight),
            Exercise(name: "Тяга верхнего блока", category: .back, exerciseType: .repsAndWeight),
            Exercise(name: "Тяга штанги в наклоне", category: .back, exerciseType: .repsAndWeight),
            Exercise(name: "Тяга гантели одной рукой", category: .back, exerciseType: .repsAndWeight),
            Exercise(name: "Горизонтальная тяга", category: .back, exerciseType: .repsAndWeight),
            
            // Ноги
            Exercise(name: "Приседания со штангой", category: .legs, exerciseType: .repsAndWeight),
            Exercise(name: "Жим ногами", category: .legs, exerciseType: .repsAndWeight),
            Exercise(name: "Выпады с гантелями", category: .legs, exerciseType: .repsAndWeight),
            Exercise(name: "Разгибания ног", category: .legs, exerciseType: .repsAndWeight),
            Exercise(name: "Сгибания ног", category: .legs, exerciseType: .repsAndWeight),
            Exercise(name: "Подъемы на носки", category: .legs, exerciseType: .repsAndWeight),
            
            // Плечи
            Exercise(name: "Жим гантелей стоя", category: .shoulders, exerciseType: .repsAndWeight),
            Exercise(name: "Разведение гантелей в стороны", category: .shoulders, exerciseType: .repsAndWeight),
            Exercise(name: "Разведение гантелей в наклоне", category: .shoulders, exerciseType: .repsAndWeight),
            Exercise(name: "Жим Арнольда", category: .shoulders, exerciseType: .repsAndWeight),
            
            // Руки
            Exercise(name: "Подъем на бицепс", category: .arms, exerciseType: .repsAndWeight),
            Exercise(name: "Молотки", category: .arms, exerciseType: .repsAndWeight),
            Exercise(name: "Разгибания на трицепс", category: .arms, exerciseType: .repsAndWeight),
            Exercise(name: "Отжимания на брусьях", category: .arms, exerciseType: .repsAndWeight),
            
            // Пресс
            Exercise(name: "Скручивания", category: .core, exerciseType: .repsAndWeight),
            Exercise(name: "Планка", category: .core, exerciseType: .timeOnly),
            Exercise(name: "Подъемы ног", category: .core, exerciseType: .repsAndWeight),
            
            // Кардио
            Exercise(name: "Бег", category: .cardio, exerciseType: .timeOnly),
            Exercise(name: "Велотренажер", category: .cardio, exerciseType: .timeOnly),
            Exercise(name: "Эллипс", category: .cardio, exerciseType: .timeOnly)
        ]
        
        exercises = defaultExercises
    }
    
    private func loadCustomExercises() {
        let customExercises = UserDefaultsManager.shared.loadCustomExercises()
        exercises.append(contentsOf: customExercises)
    }
    
    func addCustomExercise(name: String, category: Exercise.ExerciseCategory, exerciseType: Exercise.ExerciseType) {
        let newExercise = Exercise(name: name, category: category, exerciseType: exerciseType, isCustom: true)
        exercises.append(newExercise)
        saveCustomExercises()
    }
    
    private func saveCustomExercises() {
        let customExercises = exercises.filter { $0.isCustom }
        UserDefaultsManager.shared.saveCustomExercises(customExercises)
    }
    
    func getExercisesByCategory(_ category: Exercise.ExerciseCategory) -> [Exercise] {
        return exercises.filter { $0.category == category }
    }
    
    func deleteExercise(_ exercise: Exercise) {
        exercises.removeAll { $0.id == exercise.id }
        saveCustomExercises()
    }
    
    func deleteCustomExercise(_ exercise: Exercise) {
        exercises.removeAll { $0.id == exercise.id }
        saveCustomExercises()
    }
    
    func clearCustomExercises() {
        exercises.removeAll { $0.isCustom }
        saveCustomExercises()
    }
    
    func clearAllExercises() {
        exercises.removeAll()
        saveCustomExercises()
    }
    
    func restoreDefaultExercises() {
        // Очищаем все упражнения и загружаем базовые заново
        exercises.removeAll()
        loadDefaultExercises()
        saveCustomExercises()
    }
}

// MARK: - Workout Store
class WorkoutStore: ObservableObject {
    @Published var workouts: [Workout] = [] // Завершенные тренировки (история)
    @Published var createdWorkouts: [Workout] = [] // Созданные, но не запущенные тренировки
    @Published var activeWorkout: Workout?
    @Published var shouldSwitchToActiveTab = false
    
    init() {
        loadWorkouts()
        loadCreatedWorkouts()
    }
    
    func createWorkout(name: String, exercises: [WorkoutExercise]) {
        print("DEBUG: Создаем тренировку с названием: '\(name)'")
        print("DEBUG: Количество упражнений: \(exercises.count)")
        
        let newWorkout = Workout(
            name: name,
            exercises: exercises,
            date: Date()
        )
        
        print("DEBUG: Тренировка создана: '\(newWorkout.name)'")
        
        createdWorkouts.append(newWorkout)
        saveCreatedWorkouts()
        
        print("DEBUG: Тренировка добавлена в createdWorkouts. Всего созданных: \(createdWorkouts.count)")
    }
    
    func startWorkout(_ workout: Workout) {
        print("DEBUG: Запускаем тренировку: '\(workout.name)'")
        
        // Создаем копию тренировки для активной сессии с новым ID
        var activeWorkoutCopy = workout
        activeWorkoutCopy.id = UUID() // Создаем новый уникальный ID
        activeWorkoutCopy.isActive = true
        activeWorkoutCopy.date = Date()
        activeWorkoutCopy.startTime = Date()
        
        print("DEBUG: Активная тренировка: '\(activeWorkoutCopy.name)' с новым ID: \(activeWorkoutCopy.id)")
        
        // Сбрасываем прогресс всех подходов
        for i in 0..<activeWorkoutCopy.exercises.count {
            for j in 0..<activeWorkoutCopy.exercises[i].sets.count {
                activeWorkoutCopy.exercises[i].sets[j].isCompleted = false
                activeWorkoutCopy.exercises[i].sets[j].actualReps = nil
                activeWorkoutCopy.exercises[i].sets[j].actualWeight = nil
            }
        }
        
        activeWorkout = activeWorkoutCopy
        shouldSwitchToActiveTab = true
        
        // Сбрасываем прогресс в оригинальной тренировке в createdWorkouts
        if let index = createdWorkouts.firstIndex(where: { $0.id == workout.id }) {
            for i in 0..<createdWorkouts[index].exercises.count {
                for j in 0..<createdWorkouts[index].exercises[i].sets.count {
                    createdWorkouts[index].exercises[i].sets[j].isCompleted = false
                    createdWorkouts[index].exercises[i].sets[j].actualReps = nil
                    createdWorkouts[index].exercises[i].sets[j].actualWeight = nil
                }
            }
            saveCreatedWorkouts()
        }
        
        print("DEBUG: Тренировка запущена (прогресс сброшен в createdWorkouts)")
    }
    
    func completeSet(exerciseIndex: Int, setIndex: Int, actualReps: Int, actualWeight: Int) {
        guard var workout = activeWorkout else { 
            print("DEBUG: Нет активной тренировки для завершения подхода")
            return 
        }
        
        print("DEBUG: Завершаем подход \(setIndex + 1) упражнения \(exerciseIndex + 1): \(actualReps) × \(actualWeight) кг")
        
        workout.exercises[exerciseIndex].sets[setIndex].isCompleted = true
        workout.exercises[exerciseIndex].sets[setIndex].actualReps = actualReps
        workout.exercises[exerciseIndex].sets[setIndex].actualWeight = actualWeight
        
        activeWorkout = workout
        
        // Проверяем общий прогресс
        let totalSets = workout.exercises.reduce(0) { $0 + $1.sets.count }
        let completedSets = workout.exercises.reduce(0) { total, exercise in
            total + exercise.sets.filter { $0.isCompleted }.count
        }
        print("DEBUG: Прогресс: \(completedSets)/\(totalSets) подходов")
    }
    
    func completeSetWithTime(exerciseIndex: Int, setIndex: Int, actualTime: Int) {
        guard var workout = activeWorkout else { 
            print("DEBUG: Нет активной тренировки для завершения подхода")
            return 
        }
        
        let minutes = actualTime / 60
        let seconds = actualTime % 60
        print("DEBUG: Завершаем подход \(setIndex + 1) упражнения \(exerciseIndex + 1): \(minutes):\(String(format: "%02d", seconds))")
        
        workout.exercises[exerciseIndex].sets[setIndex].isCompleted = true
        workout.exercises[exerciseIndex].sets[setIndex].actualTime = actualTime
        
        activeWorkout = workout
        
        // Проверяем общий прогресс
        let totalSets = workout.exercises.reduce(0) { $0 + $1.sets.count }
        let completedSets = workout.exercises.reduce(0) { total, exercise in
            total + exercise.sets.filter { $0.isCompleted }.count
        }
        print("DEBUG: Прогресс: \(completedSets)/\(totalSets) подходов")
    }
    
    func finishWorkout() {
        guard var workout = activeWorkout else { 
            print("DEBUG: Нет активной тренировки для завершения")
            return 
        }
        
        print("DEBUG: Завершаем тренировку: '\(workout.name)' с ID: \(workout.id)")
        print("DEBUG: Количество упражнений: \(workout.exercises.count)")
        
        // Записываем время окончания тренировки
        workout.endTime = Date()
        workout.isActive = false
        
        print("DEBUG: Тренировка после завершения: '\(workout.name)' с ID: \(workout.id)")
        
        // Проверяем, что есть завершенные подходы
        let completedSets = workout.exercises.reduce(0) { total, exercise in
            total + exercise.sets.filter { $0.isCompleted }.count
        }
        print("DEBUG: Завершено подходов: \(completedSets)")
        
        // Сохраняем завершенную тренировку в историю
        workouts.append(workout)
        saveWorkouts()
        
        print("DEBUG: Тренировка с ID \(workout.id) сохранена в историю. Всего в истории: \(workouts.count)")
        print("DEBUG: Последняя тренировка в истории: '\(workouts.last?.name ?? "НЕТ")' с ID: \(workouts.last?.id ?? UUID())")
        
        // Очищаем активную тренировку
        activeWorkout = nil
        
        print("DEBUG: Тренировка завершена. Оригинальная тренировка остается в createdWorkouts для повторного использования")
    }
    
    func deleteWorkout(_ workout: Workout) {
        workouts.removeAll { $0.id == workout.id }
        saveWorkouts()
    }
    
    func deleteCreatedWorkout(_ workout: Workout) {
        createdWorkouts.removeAll { $0.id == workout.id }
        saveCreatedWorkouts()
    }
    
    func updateCreatedWorkout(_ workout: Workout) {
        if let index = createdWorkouts.firstIndex(where: { $0.id == workout.id }) {
            createdWorkouts[index] = workout
            saveCreatedWorkouts()
            print("DEBUG: Тренировка '\(workout.name)' обновлена")
        }
    }
    
    func clearAllData() {
        workouts.removeAll()
        createdWorkouts.removeAll()
        activeWorkout = nil
        saveWorkouts()
        saveCreatedWorkouts()
    }
    
    func clearCreatedWorkouts() {
        createdWorkouts.removeAll()
        saveCreatedWorkouts()
    }
    
    func duplicateWorkout(_ workout: Workout) {
        var duplicatedWorkout = workout
        duplicatedWorkout.id = UUID() // Новый ID для копии
        duplicatedWorkout.date = Date() // Новая дата создания
        duplicatedWorkout.isActive = false
        duplicatedWorkout.startTime = nil
        duplicatedWorkout.endTime = nil
        
        // Сбрасываем прогресс всех подходов
        for i in 0..<duplicatedWorkout.exercises.count {
            for j in 0..<duplicatedWorkout.exercises[i].sets.count {
                duplicatedWorkout.exercises[i].sets[j].isCompleted = false
                duplicatedWorkout.exercises[i].sets[j].actualReps = nil
                duplicatedWorkout.exercises[i].sets[j].actualWeight = nil
                duplicatedWorkout.exercises[i].sets[j].actualTime = nil
            }
        }
        
        createdWorkouts.append(duplicatedWorkout)
        saveCreatedWorkouts()
        
        print("DEBUG: Тренировка '\(workout.name)' продублирована")
    }
    
    func importWorkout(from jsonString: String) -> Bool {
        guard let workout = UserDefaultsManager.shared.importWorkout(from: jsonString) else {
            print("DEBUG: Не удалось импортировать тренировку")
            return false
        }
        
        return addImportedWorkout(workout)
    }
    
    func importWorkoutFromFile(_ fileURL: URL) -> Bool {
        guard let workout = UserDefaultsManager.shared.importWorkoutFromFile(fileURL) else {
            print("DEBUG: Не удалось импортировать тренировку из файла")
            return false
        }
        
        return addImportedWorkout(workout)
    }
    
    private func addImportedWorkout(_ workout: Workout) -> Bool {
        // Создаем копию для импорта с новым ID и сброшенным прогрессом
        var importedWorkout = workout
        importedWorkout.id = UUID()
        importedWorkout.date = Date()
        importedWorkout.isActive = false
        importedWorkout.startTime = nil
        importedWorkout.endTime = nil
        
        // Сбрасываем прогресс всех подходов
        for i in 0..<importedWorkout.exercises.count {
            for j in 0..<importedWorkout.exercises[i].sets.count {
                importedWorkout.exercises[i].sets[j].isCompleted = false
                importedWorkout.exercises[i].sets[j].actualReps = nil
                importedWorkout.exercises[i].sets[j].actualWeight = nil
            }
        }
        
        // Добавляем тренировку в основной поток для обновления UI
        DispatchQueue.main.async {
            self.createdWorkouts.append(importedWorkout)
            self.saveCreatedWorkouts()
            print("DEBUG: Тренировка '\(workout.name)' успешно импортирована и добавлена в UI")
            print("DEBUG: Всего созданных тренировок: \(self.createdWorkouts.count)")
            
            // Принудительно обновляем UI
            self.objectWillChange.send()
        }
        
        return true
    }
    
    private func loadWorkouts() {
        workouts = UserDefaultsManager.shared.loadWorkouts()
        print("DEBUG: Загружено тренировок из истории: \(workouts.count)")
        for (index, workout) in workouts.enumerated() {
            print("DEBUG: [\(index)] '\(workout.name)': \(workout.exercises.count) упражнений, завершено подходов: \(workout.exercises.reduce(0) { total, exercise in total + exercise.sets.filter { $0.isCompleted }.count })")
        }
    }
    
    private func saveWorkouts() {
        UserDefaultsManager.shared.saveWorkouts(workouts)
    }
    
    private func loadCreatedWorkouts() {
        createdWorkouts = UserDefaultsManager.shared.loadCreatedWorkouts()
    }
    
    private func saveCreatedWorkouts() {
        UserDefaultsManager.shared.saveCreatedWorkouts(createdWorkouts)
    }
}
