//
//  UserDefaultsManager.swift
//  triza
//
//  Created by Дмитрий Алиев on 26.08.2025.
//

import Foundation

class UserDefaultsManager {
    static let shared = UserDefaultsManager()
    
    private init() {}
    
    // MARK: - Workouts
    func saveWorkouts(_ workouts: [Workout]) {
        if let encodedData = try? JSONEncoder().encode(workouts) {
            UserDefaults.standard.set(encodedData, forKey: AppConstants.StorageKeys.workouts)
        }
    }
    
    func loadWorkouts() -> [Workout] {
        guard let data = UserDefaults.standard.data(forKey: AppConstants.StorageKeys.workouts),
              let workouts = try? JSONDecoder().decode([Workout].self, from: data) else {
            return []
        }
        return workouts
    }
    
    func saveCreatedWorkouts(_ workouts: [Workout]) {
        if let encodedData = try? JSONEncoder().encode(workouts) {
            UserDefaults.standard.set(encodedData, forKey: AppConstants.StorageKeys.createdWorkouts)
        }
    }
    
    func loadCreatedWorkouts() -> [Workout] {
        guard let data = UserDefaults.standard.data(forKey: AppConstants.StorageKeys.createdWorkouts),
              let workouts = try? JSONDecoder().decode([Workout].self, from: data) else {
            return []
        }
        return workouts
    }
    
    // MARK: - Custom Exercises
    func saveCustomExercises(_ exercises: [Exercise]) {
        if let encodedData = try? JSONEncoder().encode(exercises) {
            UserDefaults.standard.set(encodedData, forKey: AppConstants.StorageKeys.customExercises)
        }
    }
    
    func loadCustomExercises() -> [Exercise] {
        guard let data = UserDefaults.standard.data(forKey: AppConstants.StorageKeys.customExercises),
              let exercises = try? JSONDecoder().decode([Exercise].self, from: data) else {
            return []
        }
        return exercises
    }
    
    // MARK: - User Preferences
    func saveUserPreferences(_ preferences: [String: Any]) {
        UserDefaults.standard.set(preferences, forKey: AppConstants.StorageKeys.userPreferences)
    }
    
    func loadUserPreferences() -> [String: Any] {
        return UserDefaults.standard.dictionary(forKey: AppConstants.StorageKeys.userPreferences) ?? [:]
    }
    
    // MARK: - Utility Methods
    func clearAllData() {
        UserDefaults.standard.removeObject(forKey: AppConstants.StorageKeys.workouts)
        UserDefaults.standard.removeObject(forKey: AppConstants.StorageKeys.createdWorkouts)
        UserDefaults.standard.removeObject(forKey: AppConstants.StorageKeys.customExercises)
        UserDefaults.standard.removeObject(forKey: AppConstants.StorageKeys.userPreferences)
    }
    
    func clearWorkouts() {
        UserDefaults.standard.removeObject(forKey: AppConstants.StorageKeys.workouts)
    }
    
    func clearCreatedWorkouts() {
        UserDefaults.standard.removeObject(forKey: AppConstants.StorageKeys.createdWorkouts)
    }
    
    func clearCustomExercises() {
        UserDefaults.standard.removeObject(forKey: AppConstants.StorageKeys.customExercises)
    }
    
    // MARK: - Data Export/Import
    func exportData() -> Data? {
        let exportData = ExportData(
            workouts: loadWorkouts(),
            customExercises: loadCustomExercises(),
            userPreferences: loadUserPreferences()
        )
        return try? JSONEncoder().encode(exportData)
    }
    
    func exportWorkout(_ workout: Workout) -> Data? {
        print("DEBUG: Создание WorkoutExport для тренировки: '\(workout.name)'")
        let workoutExport = WorkoutExport(from: workout)
        
        do {
            let data = try JSONEncoder().encode(workoutExport)
            print("DEBUG: WorkoutExport успешно закодирован, размер: \(data.count) байт")
            return data
        } catch {
            print("DEBUG: Ошибка при кодировании WorkoutExport: \(error)")
            return nil
        }
    }
    
    func exportWorkoutToFile(_ workout: Workout) -> URL? {
        print("DEBUG: Экспорт тренировки в файл: '\(workout.name)'")
        
        guard let data = exportWorkout(workout) else { 
            print("DEBUG: Не удалось экспортировать тренировку в JSON")
            return nil 
        }
        
        print("DEBUG: JSON данные созданы, размер: \(data.count) байт")
        
        // Создаем безопасное имя файла
        let safeName = workout.name.replacingOccurrences(of: " ", with: "_")
            .replacingOccurrences(of: "/", with: "_")
            .replacingOccurrences(of: "\\", with: "_")
            .replacingOccurrences(of: ":", with: "_")
        
        let fileName = "\(safeName).fit"
        print("DEBUG: Имя файла: \(fileName)")
        
        // Получаем временную директорию
        let tempDir = FileManager.default.temporaryDirectory
        let fileURL = tempDir.appendingPathComponent(fileName)
        print("DEBUG: Путь к файлу: \(fileURL.path)")
        
        do {
            try data.write(to: fileURL)
            print("DEBUG: Файл успешно создан")
            return fileURL
        } catch {
            print("DEBUG: Ошибка при создании файла: \(error)")
            return nil
        }
    }
    
    func exportWorkoutAsText(_ workout: Workout) -> String {
        var text = "=== ТРЕНИРОВКА ===\n"
        text += "Название: \(workout.name)\n"
        text += "Дата: \(workout.date.formattedDate())\n"
        text += "Время: \(workout.date.formattedTime())\n"
        text += "Длительность: \(workout.formattedDuration)\n\n"
        
        let totalSets = workout.exercises.reduce(0) { $0 + $1.sets.count }
        let completedSets = workout.exercises.reduce(0) { total, exercise in
            total + exercise.sets.filter { $0.isCompleted }.count
        }
        
        text += "СТАТИСТИКА:\n"
        text += "- Выполнено подходов: \(completedSets)/\(totalSets)\n"
        text += "- Количество упражнений: \(workout.exercises.count)\n\n"
        
        text += "УПРАЖНЕНИЯ:\n"
        for (exerciseIndex, exercise) in workout.exercises.enumerated() {
            text += "\n\(exerciseIndex + 1). \(exercise.exercise.name)\n"
            
            for (setIndex, set) in exercise.sets.enumerated() {
                if set.isCompleted {
                    if exercise.exercise.exerciseType == .timeOnly {
                        let actualTime = set.actualTime ?? 0
                        let minutes = actualTime / 60
                        let seconds = actualTime % 60
                        let actualTimeStr = String(format: "%d:%02d", minutes, seconds)
                        
                        text += "   Подход \(setIndex + 1): \(actualTimeStr)"
                        if set.targetTime != actualTime {
                            let targetMinutes = set.targetTime / 60
                            let targetSeconds = set.targetTime % 60
                            let targetTimeStr = String(format: "%d:%02d", targetMinutes, targetSeconds)
                            text += " (цель: \(targetTimeStr))"
                        }
                        text += "\n"
                    } else {
                        let actualReps = set.actualReps ?? 0
                        let actualWeight = set.actualWeight ?? 0
                        text += "   Подход \(setIndex + 1): \(actualReps) × \(actualWeight) кг"
                        if set.targetReps != actualReps || set.targetWeight != actualWeight {
                            text += " (цель: \(set.targetReps) × \(set.targetWeight) кг)"
                        }
                        text += "\n"
                    }
                }
            }
        }
        
        text += "\n=== КОНЕЦ ТРЕНИРОВКИ ===\n"
        
        return text
    }
    
    func importData(_ data: Data) -> Bool {
        guard let exportData = try? JSONDecoder().decode(ExportData.self, from: data) else {
            return false
        }
        
        saveWorkouts(exportData.workouts)
        saveCustomExercises(exportData.customExercises)
        saveUserPreferences(exportData.userPreferences)
        
        return true
    }
    
    func importWorkout(from jsonString: String) -> Workout? {
        guard let data = jsonString.data(using: .utf8) else {
            print("DEBUG: Не удалось преобразовать строку в данные")
            return nil
        }
        
        do {
            let workoutExport = try JSONDecoder().decode(WorkoutExport.self, from: data)
            let workout = workoutExport.toWorkout()
            print("DEBUG: Успешно импортирована тренировка: '\(workout.name)'")
            return workout
        } catch {
            print("DEBUG: Ошибка при импорте тренировки: \(error)")
            return nil
        }
    }
    
    func importWorkoutFromFile(_ fileURL: URL) -> Workout? {
        do {
            print("DEBUG: Попытка импорта файла: \(fileURL.path)")
            print("DEBUG: URL схема: \(fileURL.scheme ?? "nil")")
            print("DEBUG: URL хост: \(fileURL.host ?? "nil")")
            
            // Проверяем, находится ли файл в Inbox
            if fileURL.path.contains("/Inbox/") {
                print("DEBUG: Файл находится в Inbox, используем прямой доступ")
                // Для файлов в Inbox не нужно использовать startAccessingSecurityScopedResource
                let data = try Data(contentsOf: fileURL)
                let workoutExport = try JSONDecoder().decode(WorkoutExport.self, from: data)
                let workout = workoutExport.toWorkout()
                print("DEBUG: Успешно импортирована тренировка из файла: '\(workout.name)'")
                
                // Удаляем файл из Inbox после успешного импорта
                try? FileManager.default.removeItem(at: fileURL)
                print("DEBUG: Файл удален из Inbox")
                
                return workout
            } else {
                // Для всех остальных файлов (включая iCloud Drive) используем security scoped resource
                print("DEBUG: Используем security scoped resource для доступа к файлу")
                
                // Проверяем, является ли это файлом из iCloud Drive или File Provider
                let isICloudFile = fileURL.path.contains("Mobile Documents") || fileURL.path.contains("iCloud")
                let isFileProviderFile = fileURL.path.contains("File Provider Storage") || fileURL.path.contains("AppGroup")
                print("DEBUG: Это файл из iCloud: \(isICloudFile)")
                print("DEBUG: Это файл из File Provider: \(isFileProviderFile)")
                
                guard fileURL.startAccessingSecurityScopedResource() else {
                    print("DEBUG: Не удалось получить доступ к файлу: \(fileURL)")
                    return nil
                }
                
                defer {
                    // Всегда освобождаем доступ к файлу
                    fileURL.stopAccessingSecurityScopedResource()
                    print("DEBUG: Доступ к файлу освобожден")
                }
                
                // Для файлов из iCloud Drive и File Provider не проверяем существование через FileManager
                if isICloudFile || isFileProviderFile {
                    print("DEBUG: Файл из iCloud или File Provider, пропускаем проверку существования")
                } else {
                    // Проверяем, что файл существует после получения доступа (только для локальных файлов)
                    guard FileManager.default.fileExists(atPath: fileURL.path) else {
                        print("DEBUG: Файл не существует после получения доступа: \(fileURL.path)")
                        return nil
                    }
                }
                
                print("DEBUG: Файл доступен, читаем данные...")
                
                // Пробуем прочитать данные напрямую
                let data: Data
                do {
                    data = try Data(contentsOf: fileURL)
                    print("DEBUG: Данные прочитаны напрямую, размер: \(data.count) байт")
                } catch {
                    print("DEBUG: Ошибка при прямом чтении: \(error)")
                    
                    // Если прямой доступ не работает, пробуем копировать во временную директорию
                    if isICloudFile || isFileProviderFile {
                        print("DEBUG: Пробуем копировать файл во временную директорию...")
                        
                        let tempDir = FileManager.default.temporaryDirectory
                        let tempFileName = "temp_import_\(UUID().uuidString).fit"
                        let tempFileURL = tempDir.appendingPathComponent(tempFileName)
                        
                        do {
                            try FileManager.default.copyItem(at: fileURL, to: tempFileURL)
                            print("DEBUG: Файл скопирован во временную директорию: \(tempFileURL.path)")
                            
                            data = try Data(contentsOf: tempFileURL)
                            print("DEBUG: Данные прочитаны из временного файла, размер: \(data.count) байт")
                            
                            // Удаляем временный файл
                            try? FileManager.default.removeItem(at: tempFileURL)
                            print("DEBUG: Временный файл удален")
                            
                        } catch {
                            print("DEBUG: Ошибка при копировании файла: \(error)")
                            return nil
                        }
                    } else {
                        return nil
                    }
                }
                
                let workoutExport = try JSONDecoder().decode(WorkoutExport.self, from: data)
                let workout = workoutExport.toWorkout()
                print("DEBUG: Успешно импортирована тренировка из файла: '\(workout.name)'")
                return workout
            }
        } catch {
            print("DEBUG: Ошибка при импорте тренировки из файла: \(error)")
            print("DEBUG: Тип ошибки: \(type(of: error))")
            
            if let decodingError = error as? DecodingError {
                switch decodingError {
                case .dataCorrupted(let context):
                    print("DEBUG: Данные повреждены: \(context.debugDescription)")
                case .keyNotFound(let key, let context):
                    print("DEBUG: Ключ не найден: \(key.stringValue), \(context.debugDescription)")
                case .typeMismatch(let type, let context):
                    print("DEBUG: Несоответствие типа: \(type), \(context.debugDescription)")
                case .valueNotFound(let type, let context):
                    print("DEBUG: Значение не найдено: \(type), \(context.debugDescription)")
                @unknown default:
                    print("DEBUG: Неизвестная ошибка декодирования")
                }
            }
            
            return nil
        }
    }
}

// MARK: - Export Data Structure
struct ExportData: Codable {
    let workouts: [Workout]
    let customExercises: [Exercise]
    let userPreferences: [String: String]
    let exportDate: Date
    
    init(workouts: [Workout], customExercises: [Exercise], userPreferences: [String: Any]) {
        self.workouts = workouts
        self.customExercises = customExercises
        self.userPreferences = userPreferences.mapValues { value in
            if let stringValue = value as? String {
                return stringValue
            } else {
                return String(describing: value)
            }
        }
        self.exportDate = Date()
    }
}
