//
//  ActiveWorkoutView.swift
//  triza
//
//  Created by Дмитрий Алиев on 26.08.2025.
//

import SwiftUI

struct ActiveWorkoutView: View {
    @EnvironmentObject var workoutStore: WorkoutStore
    
    var body: some View {
        NavigationView {
            Group {
                if let activeWorkout = workoutStore.activeWorkout {
                    ActiveWorkoutContent(workout: activeWorkout)
                } else {
                    NoActiveWorkoutView()
                }
            }
            .navigationTitle("Тренировка")
        }
    }
}

struct NoActiveWorkoutView: View {
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "play.circle")
                .font(.system(size: 80))
                .foregroundColor(.gray)
            
            Text("Нет активной тренировки")
                .font(.title2)
                .fontWeight(.semibold)
                .foregroundColor(.primary)
            
            Text("Перейдите на вкладку 'Тренировки' и запустите одну из созданных тренировок")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

struct ActiveWorkoutContent: View {
    @EnvironmentObject var workoutStore: WorkoutStore
    let workout: Workout
    
    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                // Заголовок тренировки
                WorkoutHeader(workout: workout)
                
                // Прогресс тренировки
                WorkoutProgressView(workout: workout)
                
                // Список упражнений
                ForEach(workout.exercises.indices, id: \.self) { exerciseIndex in
                    ActiveExerciseView(
                        exercise: workout.exercises[exerciseIndex],
                        exerciseIndex: exerciseIndex
                    )
                }
                
                // Кнопка завершения
                Button("Завершить тренировку") {
                    workoutStore.finishWorkout()
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .padding()
            }
            .padding()
        }
    }
}

struct WorkoutHeader: View {
    let workout: Workout
    
    var body: some View {
        VStack(spacing: 8) {
            Text(workout.name)
                .font(.title2)
                .fontWeight(.bold)
            
            Text("Начата: \(workout.date, style: .time)")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color.customYellow.opacity(0.1))
        .cornerRadius(12)
    }
}

struct WorkoutProgressView: View {
    let workout: Workout
    
    private var completedSets: Int {
        workout.exercises.reduce(0) { total, exercise in
            total + exercise.sets.filter { $0.isCompleted }.count
        }
    }
    
    private var totalSets: Int {
        workout.exercises.reduce(0) { total, exercise in
            total + exercise.sets.count
        }
    }
    
    var body: some View {
        VStack(spacing: 8) {
            HStack {
                Text("Прогресс")
                    .font(.headline)
                
                Spacer()
                
                Text("\(completedSets)/\(totalSets)")
                    .font(.headline)
                    .foregroundColor(.customYellow)
            }
            
            ProgressView(value: Double(completedSets), total: Double(totalSets))
                .progressViewStyle(LinearProgressViewStyle(tint: .customYellow))
        }
        .padding()
        .background(Color.customDarkGray)
        .cornerRadius(12)
    }
}

struct ActiveExerciseView: View {
    @EnvironmentObject var workoutStore: WorkoutStore
    let exercise: WorkoutExercise
    let exerciseIndex: Int
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Заголовок упражнения
            HStack {
                VStack(alignment: .leading) {
                    Text(exercise.exercise.name)
                        .font(.headline)
                        .fontWeight(.semibold)
                    
                    Text("\(exercise.sets.count) подходов")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                // Прогресс упражнения
                let completedSets = exercise.sets.filter { $0.isCompleted }.count
                Text("\(completedSets)/\(exercise.sets.count)")
                    .font(.caption)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(completedSets == exercise.sets.count ? Color.customYellow.opacity(0.3) : Color.customYellow.opacity(0.2))
                    .cornerRadius(8)
            }
            
            // Список подходов
            ForEach(exercise.sets.indices, id: \.self) { setIndex in
                ActiveSetView(
                    set: exercise.sets[setIndex],
                    setIndex: setIndex,
                    exerciseIndex: exerciseIndex,
                    exerciseType: exercise.exercise.exerciseType
                )
            }
        }
        .padding()
        .background(Color.customBlack)
        .cornerRadius(12)
    }
}

struct ActiveSetView: View {
    @EnvironmentObject var workoutStore: WorkoutStore
    let set: ExerciseSet
    let setIndex: Int
    let exerciseIndex: Int
    let exerciseType: Exercise.ExerciseType
    
    @State private var showingSetCompletion = false
    @State private var actualReps = ""
    @State private var actualWeight = ""
    
    var body: some View {
        HStack {
            // Номер подхода
            Text("\(setIndex + 1)")
                .font(.caption)
                .fontWeight(.semibold)
                .frame(width: 24, height: 24)
                .background(set.isCompleted ? Color.customYellow : Color.customLightGray)
                .foregroundColor(set.isCompleted ? .black : .white)
                .cornerRadius(12)
            
            // Целевые показатели
            VStack(alignment: .leading, spacing: 2) {
                if exerciseType == .timeOnly {
                    Text("Цель: \(set.formattedTargetTime)")
                        .font(.body)
                        .foregroundColor(.primary)
                    
                    if set.isCompleted {
                        let actualTime = set.actualTime ?? 0
                        let minutes = actualTime / 60
                        let seconds = actualTime % 60
                        let actualTimeStr = String(format: "%d:%02d", minutes, seconds)
                        Text("Выполнено: \(actualTimeStr)")
                            .font(.caption)
                            .foregroundColor(.customYellow)
                    }
                } else {
                    Text("Цель: \(set.targetReps) × \(set.targetWeight) кг")
                        .font(.body)
                        .foregroundColor(.primary)
                    
                    if set.isCompleted {
                        let actualReps = set.actualReps ?? 0
                        let actualWeight = set.actualWeight ?? 0
                        Text("Выполнено: \(actualReps) × \(actualWeight) кг")
                            .font(.caption)
                            .foregroundColor(.customYellow)
                    }
                }
            }
            
            Spacer()
            
            // Кнопки завершения
            if set.isCompleted {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundColor(.customYellow)
                    .font(.title2)
            } else {
                HStack(spacing: 8) {
                    Button(action: {
                        if exerciseType == .timeOnly {
                            workoutStore.completeSetWithTime(
                                exerciseIndex: exerciseIndex,
                                setIndex: setIndex,
                                actualTime: set.targetTime
                            )
                        } else {
                            workoutStore.completeSet(
                                exerciseIndex: exerciseIndex,
                                setIndex: setIndex,
                                actualReps: set.targetReps,
                                actualWeight: set.targetWeight
                            )
                        }
                    }) {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(.yellow)
                            .font(.title2)
                    }
                    .buttonStyle(.plain)
                    
                    Button(action: {
                        if exerciseType == .timeOnly {
                            actualReps = String(set.targetTime)
                            actualWeight = "0"
                        } else {
                            actualReps = String(set.targetReps)
                            actualWeight = String(set.targetWeight)
                        }
                        showingSetCompletion = true
                    }) {
                        Image(systemName: "pencil.circle.fill")
                            .foregroundColor(.yellow)
                            .font(.title2)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding(.vertical, 4)
        .sheet(isPresented: $showingSetCompletion) {
            SetCompletionView(
                set: set,
                exerciseType: exerciseType,
                actualReps: $actualReps,
                actualWeight: $actualWeight,
                onComplete: {
                    if exerciseType == .timeOnly {
                        if let time = Int(actualReps) {
                            workoutStore.completeSetWithTime(
                                exerciseIndex: exerciseIndex,
                                setIndex: setIndex,
                                actualTime: time
                            )
                        }
                    } else {
                        if let reps = Int(actualReps), let weight = Int(actualWeight) {
                            workoutStore.completeSet(
                                exerciseIndex: exerciseIndex,
                                setIndex: setIndex,
                                actualReps: reps,
                                actualWeight: weight
                            )
                        }
                    }
                    showingSetCompletion = false
                }
            )
        }
    }
}

struct SetCompletionView: View {
    @Environment(\.dismiss) var dismiss
    let set: ExerciseSet
    let exerciseType: Exercise.ExerciseType
    @Binding var actualReps: String
    @Binding var actualWeight: String
    let onComplete: () -> Void
    
    @State private var actualRepsInt: Int
    @State private var actualWeightInt: Int
    @State private var actualTimeInt: Int
    
    init(set: ExerciseSet, exerciseType: Exercise.ExerciseType, actualReps: Binding<String>, actualWeight: Binding<String>, onComplete: @escaping () -> Void) {
        self.set = set
        self.exerciseType = exerciseType
        self._actualReps = actualReps
        self._actualWeight = actualWeight
        self.onComplete = onComplete
        
        // Инициализируем локальные переменные
        if exerciseType == .timeOnly {
            self._actualRepsInt = State(initialValue: 0)
            self._actualWeightInt = State(initialValue: 0)
            self._actualTimeInt = State(initialValue: Int(actualReps.wrappedValue) ?? set.targetTime)
        } else {
            self._actualRepsInt = State(initialValue: Int(actualReps.wrappedValue) ?? set.targetReps)
            self._actualWeightInt = State(initialValue: Int(actualWeight.wrappedValue) ?? set.targetWeight)
            self._actualTimeInt = State(initialValue: set.targetTime)
        }
    }
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Фактические результаты")) {
                    if exerciseType == .timeOnly {
                        HStack {
                            Text("Время выполнения:")
                            Spacer()
                            
                            HStack(spacing: 12) {
                                Button(action: {
                                    if actualTimeInt > 30 {
                                        actualTimeInt -= 30
                                    }
                                }) {
                                    Image(systemName: "minus.circle.fill")
                                        .foregroundColor(.red)
                                        .font(.title2)
                                }
                                .buttonStyle(PlainButtonStyle())
                                
                                Text(String(format: "%d:%02d", actualTimeInt / 60, actualTimeInt % 60))
                                    .font(.title2)
                                    .fontWeight(.semibold)
                                    .frame(minWidth: 60)
                                
                                Button(action: {
                                    if actualTimeInt < AppConstants.Exercise.maxTime {
                                        actualTimeInt += 30
                                    }
                                }) {
                                    Image(systemName: "plus.circle.fill")
                                        .foregroundColor(.green)
                                        .font(.title2)
                                }
                                .buttonStyle(PlainButtonStyle())
                            }
                        }
                    } else {
                        HStack {
                            Text("Повторения:")
                            Spacer()
                            
                            HStack(spacing: 12) {
                                Button(action: {
                                    if actualRepsInt > 1 {
                                        actualRepsInt -= 1
                                    }
                                }) {
                                    Image(systemName: "minus.circle.fill")
                                        .foregroundColor(.red)
                                        .font(.title2)
                                }
                                .buttonStyle(PlainButtonStyle())
                                
                                Text("\(actualRepsInt)")
                                    .font(.title2)
                                    .fontWeight(.semibold)
                                    .frame(minWidth: 50)
                                
                                Button(action: {
                                    if actualRepsInt < AppConstants.Exercise.maxReps {
                                        actualRepsInt += 1
                                    }
                                }) {
                                    Image(systemName: "plus.circle.fill")
                                        .foregroundColor(.green)
                                        .font(.title2)
                                }
                                .buttonStyle(PlainButtonStyle())
                            }
                        }
                        
                        HStack {
                            Text("Вес (кг):")
                            Spacer()
                            
                            HStack(spacing: 12) {
                                Button(action: {
                                    if actualWeightInt > 1 {
                                        actualWeightInt -= 1
                                    }
                                }) {
                                    Image(systemName: "minus.circle.fill")
                                        .foregroundColor(.red)
                                        .font(.title2)
                                }
                                .buttonStyle(PlainButtonStyle())
                                
                                Text("\(actualWeightInt)")
                                    .font(.title2)
                                    .fontWeight(.semibold)
                                    .frame(minWidth: 60)
                                
                                Button(action: {
                                    if actualWeightInt < AppConstants.Exercise.maxWeight {
                                        actualWeightInt += 1
                                    }
                                }) {
                                    Image(systemName: "plus.circle.fill")
                                        .foregroundColor(.green)
                                        .font(.title2)
                                }
                                .buttonStyle(PlainButtonStyle())
                            }
                        }
                    }
                }
                
                Section(header: Text("Целевые показатели")) {
                    HStack {
                        Text("Цель:")
                        Spacer()
                        if exerciseType == .timeOnly {
                            Text(set.formattedTargetTime)
                                .foregroundColor(.secondary)
                        } else {
                            Text("\(set.targetReps) × \(set.targetWeight) кг")
                                .foregroundColor(.secondary)
                        }
                    }
                }
            }
            .navigationTitle("Завершение подхода")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Отмена") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Сохранить") {
                        // Обновляем строковые переменные перед вызовом onComplete
                        if exerciseType == .timeOnly {
                            actualReps = String(actualTimeInt)
                            actualWeight = "0"
                        } else {
                            actualReps = String(actualRepsInt)
                            actualWeight = String(actualWeightInt)
                        }
                        onComplete()
                    }
                }
            }
        }
    }
}

#Preview {
    ActiveWorkoutView()
        .environmentObject(WorkoutStore())
}
