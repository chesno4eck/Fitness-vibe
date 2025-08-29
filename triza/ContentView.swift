//
//  ContentView.swift
//  triza
//
//  Created by Дмитрий Алиев on 26.08.2025.
//

import SwiftUI

struct ContentView: View {
    @EnvironmentObject var exerciseStore: ExerciseStore
    @EnvironmentObject var workoutStore: WorkoutStore
    @State private var selectedTab = 0
    @State private var showingImportAlert = false
    @State private var importAlertMessage = ""
    @State private var importAlertTitle = ""
    @Binding var shouldSwitchToWorkoutTab: Bool
    
    var body: some View {
        TabView(selection: $selectedTab) {
            ExerciseListView()
                .tabItem {
                    Image(systemName: "dumbbell.fill")
                    Text("Упражнения")
                }
                .tag(0)
            
            WorkoutListView()
                .tabItem {
                    Image(systemName: "list.bullet")
                    Text("Тренировки")
                }
                .tag(1)
            
            ActiveWorkoutView()
                .tabItem {
                    Image(systemName: "play.circle.fill")
                    Text("Тренировка")
                }
                .tag(2)
            
            WorkoutHistoryView()
                .tabItem {
                    Image(systemName: "clock.arrow.circlepath")
                    Text("История")
                }
                .tag(3)
        }
        .preferredColorScheme(.dark)
        .onChange(of: workoutStore.shouldSwitchToActiveTab) { shouldSwitch in
            if shouldSwitch {
                selectedTab = 2
                workoutStore.shouldSwitchToActiveTab = false
            }
        }
        .onChange(of: shouldSwitchToWorkoutTab) { shouldSwitch in
            if shouldSwitch {
                selectedTab = 1
                shouldSwitchToWorkoutTab = false
            }
        }
        .alert(importAlertTitle, isPresented: $showingImportAlert) {
            Button("OK") { }
        } message: {
            Text(importAlertMessage)
        }
    }
    
    // Функции для уведомлений об импорте
    func showImportSuccess(fileName: String) {
        importAlertTitle = "Импорт успешен"
        importAlertMessage = "Тренировка успешно импортирована из файла: \(fileName)"
        showingImportAlert = true
        // Переключаемся на экран тренировок
        selectedTab = 1
    }
    
    func showImportError(fileName: String) {
        importAlertTitle = "Ошибка импорта"
        importAlertMessage = "Не удалось импортировать тренировку из файла: \(fileName). Проверьте формат файла."
        showingImportAlert = true
    }
}

#Preview {
    ContentView(shouldSwitchToWorkoutTab: .constant(false))
        .environmentObject(ExerciseStore())
        .environmentObject(WorkoutStore())
}
