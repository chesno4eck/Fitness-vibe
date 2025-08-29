//
//  trizaApp.swift
//  triza
//
//  Created by Дмитрий Алиев on 26.08.2025.
//

import SwiftUI
import UniformTypeIdentifiers

@main
struct trizaApp: App {
    @StateObject private var workoutStore = WorkoutStore()
    @StateObject private var exerciseStore = ExerciseStore()
    @State private var showingImportAlert = false
    @State private var importAlertMessage = ""
    @State private var importAlertTitle = ""
    @State private var shouldSwitchToWorkoutTab = false
    
    var body: some Scene {
        WindowGroup {
            ContentView(shouldSwitchToWorkoutTab: $shouldSwitchToWorkoutTab)
                .environmentObject(workoutStore)
                .environmentObject(exerciseStore)
                .onOpenURL { url in
                    handleIncomingURL(url)
                }
                .alert(importAlertTitle, isPresented: $showingImportAlert) {
                    Button("OK") { }
                } message: {
                    Text(importAlertMessage)
                }
        }
    }
    
    private func handleIncomingURL(_ url: URL) {
        print("DEBUG: Получен URL: \(url)")
        print("DEBUG: Расширение файла: \(url.pathExtension)")
        
        guard url.pathExtension.lowercased() == "fit" else {
            print("DEBUG: Файл не является .fit файлом")
            return
        }
        
        print("DEBUG: Попытка импорта файла: \(url.lastPathComponent)")
        
        if workoutStore.importWorkoutFromFile(url) {
            print("DEBUG: ✅ Тренировка успешно импортирована из файла: \(url.lastPathComponent)")
            // Здесь можно добавить уведомление пользователя
            showImportSuccessNotification(fileName: url.lastPathComponent)
        } else {
            print("DEBUG: ❌ Ошибка при импорте тренировки из файла: \(url.lastPathComponent)")
            // Здесь можно добавить уведомление об ошибке
            showImportErrorNotification(fileName: url.lastPathComponent)
        }
    }
    
    private func showImportSuccessNotification(fileName: String) {
        importAlertTitle = "Импорт успешен"
        importAlertMessage = "Тренировка успешно импортирована из файла: \(fileName)"
        showingImportAlert = true
        shouldSwitchToWorkoutTab = true
    }
    
    private func showImportErrorNotification(fileName: String) {
        importAlertTitle = "Ошибка импорта"
        importAlertMessage = "Не удалось импортировать тренировку из файла: \(fileName). Проверьте формат файла."
        showingImportAlert = true
    }
}
