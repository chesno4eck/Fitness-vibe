//
//  ExerciseListView.swift
//  triza
//
//  Created by Дмитрий Алиев on 26.08.2025.
//

import SwiftUI

struct ExerciseListView: View {
    @EnvironmentObject var exerciseStore: ExerciseStore
    @State private var showingAddExercise = false
    @State private var selectedCategory: Exercise.ExerciseCategory = .chest
    @State private var showingDeleteAlert = false
    @State private var exerciseToDelete: Exercise?
    
    var body: some View {
        NavigationView {
            List {
                ForEach(Exercise.ExerciseCategory.allCases, id: \.self) { category in
                    Section(header: ExerciseCategoryHeader(category: category)) {
                        ForEach(exerciseStore.getExercisesByCategory(category)) { exercise in
                            ExerciseRow(exercise: exercise)
                        }
                        .onDelete { indexSet in
                            for index in indexSet {
                                let exercisesInCategory = exerciseStore.getExercisesByCategory(category)
                                let exerciseToDelete = exercisesInCategory[index]
                                
                                if exerciseToDelete.isCustom {
                                    // Пользовательские упражнения удаляем сразу
                                    exerciseStore.deleteExercise(exerciseToDelete)
                                } else {
                                    // Базовые упражнения требуют подтверждения
                                    self.exerciseToDelete = exerciseToDelete
                                    showingDeleteAlert = true
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Упражнения")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingAddExercise = true }) {
                        Image(systemName: "plus")
                    }
                }
                
                ToolbarItem(placement: .navigationBarLeading) {
                    Menu {
                        Button("Очистить все упражнения", role: .destructive) {
                            exerciseStore.clearAllExercises()
                        }
                        Button("Очистить только пользовательские") {
                            exerciseStore.clearCustomExercises()
                        }
                        Button("Восстановить базовые упражнения") {
                            exerciseStore.restoreDefaultExercises()
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                    }
                }
            }
            .sheet(isPresented: $showingAddExercise) {
                AddExerciseView()
            }
            .alert("Удалить базовое упражнение?", isPresented: $showingDeleteAlert) {
                Button("Отмена", role: .cancel) { }
                Button("Удалить", role: .destructive) {
                    if let exercise = exerciseToDelete {
                        exerciseStore.deleteExercise(exercise)
                        exerciseToDelete = nil
                    }
                }
            } message: {
                if let exercise = exerciseToDelete {
                    Text("Вы уверены, что хотите удалить базовое упражнение '\(exercise.name)'? Это действие нельзя отменить.")
                }
            }
        }
    }
}

struct ExerciseCategoryHeader: View {
    let category: Exercise.ExerciseCategory
    
    var body: some View {
        HStack {
            Image(systemName: category.icon)
                .foregroundColor(.customYellow)
            Text(category.rawValue)
                .font(.headline)
                .foregroundColor(.white)
        }
    }
}

struct ExerciseRow: View {
    let exercise: Exercise
    
    var body: some View {
        HStack {
            VStack(alignment: .leading) {
                Text(exercise.name)
                    .font(.body)
                    .fontWeight(.medium)
                
                HStack {
                    if exercise.isCustom {
                        Text("Пользовательское")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    } else {
                        Text("Базовое")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    
                    Text("•")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Text(exercise.exerciseType.displayName)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            
            Spacer()
            
            HStack(spacing: 8) {
                Image(systemName: exercise.exerciseType == .timeOnly ? "clock" : "dumbbell.fill")
                    .foregroundColor(.customYellow)
                    .font(.caption)
                
                if exercise.isCustom {
                    Image(systemName: "person.crop.circle")
                        .foregroundColor(.customYellow)
                }
            }
        }
        .padding(.vertical, 4)
    }
}

struct AddExerciseView: View {
    @EnvironmentObject var exerciseStore: ExerciseStore
    @Environment(\.dismiss) var dismiss
    
    @State private var exerciseName = ""
    @State private var selectedCategory: Exercise.ExerciseCategory = .chest
    @State private var selectedExerciseType: Exercise.ExerciseType = .repsAndWeight
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Название упражнения")) {
                    TextField("Введите название", text: $exerciseName)
                }
                
                Section(header: Text("Категория")) {
                    Picker("Категория", selection: $selectedCategory) {
                        ForEach(Exercise.ExerciseCategory.allCases, id: \.self) { category in
                            HStack {
                                Image(systemName: category.icon)
                                Text(category.rawValue)
                            }
                            .tag(category)
                        }
                    }
                    .pickerStyle(MenuPickerStyle())
                }
                
                Section(header: Text("Тип упражнения")) {
                    Picker("Тип", selection: $selectedExerciseType) {
                        ForEach(Exercise.ExerciseType.allCases, id: \.self) { exerciseType in
                            HStack {
                                Image(systemName: exerciseType == .timeOnly ? "clock" : "dumbbell.fill")
                                Text(exerciseType.displayName)
                            }
                            .tag(exerciseType)
                        }
                    }
                    .pickerStyle(MenuPickerStyle())
                    
                    Text(selectedExerciseType == .timeOnly ? 
                        "Для упражнений без веса и повторений (бег, планка, велотренажер)" : 
                        "Для упражнений с весом и количеством повторений"
                    )
                    .font(.caption)
                    .foregroundColor(.secondary)
                }
            }
            .navigationTitle("Новое упражнение")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Отмена") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Добавить") {
                        if !exerciseName.isEmpty {
                            exerciseStore.addCustomExercise(
                                name: exerciseName, 
                                category: selectedCategory,
                                exerciseType: selectedExerciseType
                            )
                            dismiss()
                        }
                    }
                    .disabled(exerciseName.isEmpty)
                }
            }
        }
    }
}

#Preview {
    ExerciseListView()
        .environmentObject(ExerciseStore())
}
