//
//  WorkoutHistoryView.swift
//  triza
//
//  Created by Дмитрий Алиев on 26.08.2025.
//

import SwiftUI

struct WorkoutHistoryView: View {
    @EnvironmentObject var workoutStore: WorkoutStore
    
    var completedWorkouts: [Workout] {
        let workouts = workoutStore.workouts // Все тренировки в workouts уже завершенные
        print("DEBUG: WorkoutHistoryView - найдено \(workouts.count) завершенных тренировок")
        for workout in workouts {
            print("DEBUG: - \(workout.name): \(workout.exercises.count) упражнений")
        }
        return workouts
    }
    
    var body: some View {
        NavigationView {
            Group {
                if completedWorkouts.isEmpty {
                    NoHistoryView()
                } else {
                    WorkoutHistoryList(workouts: completedWorkouts)
                }
            }
            .navigationTitle("История тренировок")
        }
    }
}

struct NoHistoryView: View {
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "clock.arrow.circlepath")
                .font(.system(size: 80))
                .foregroundColor(.gray)
            
            Text("Нет завершенных тренировок")
                .font(.title2)
                .fontWeight(.semibold)
                .foregroundColor(.primary)
            
            Text("Завершите тренировку, чтобы увидеть её в истории")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

struct WorkoutHistoryList: View {
    let workouts: [Workout]
    @State private var selectedWorkout: Workout?
    @EnvironmentObject var workoutStore: WorkoutStore
    
    var body: some View {
        List {
            ForEach(workouts.sorted(by: { $0.date > $1.date })) { workout in
                WorkoutHistoryRow(workout: workout)
                    .onTapGesture {
                        print("DEBUG: Выбрана тренировка для просмотра: '\(workout.name)'")
                        selectedWorkout = workout
                        print("DEBUG: selectedWorkout установлен: '\(selectedWorkout?.name ?? "NIL")'")
                    }
            }
            .onDelete(perform: deleteWorkouts)
        }
        .sheet(item: $selectedWorkout) { workout in
            let _ = print("DEBUG: Открываем sheet с тренировкой: '\(workout.name)'")
            WorkoutDetailView(workout: workout)
        }
    }
    
    private func deleteWorkouts(offsets: IndexSet) {
        for index in offsets {
            let sortedWorkouts = workouts.sorted(by: { $0.date > $1.date })
            let workout = sortedWorkouts[index]
            workoutStore.deleteWorkout(workout)
        }
    }
}

struct WorkoutHistoryRow: View {
    let workout: Workout
    
    private var totalSets: Int {
        workout.exercises.reduce(0) { $0 + $1.sets.count }
    }
    
    private var completedSets: Int {
        workout.exercises.reduce(0) { total, exercise in
            total + exercise.sets.filter { $0.isCompleted }.count
        }
    }
    
    private var totalDuration: String {
        workout.formattedDuration
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                VStack(alignment: .leading) {
                    Text(workout.name)
                        .font(.headline)
                        .fontWeight(.semibold)
                    
                    Text(workout.date.formattedDate())
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                VStack(alignment: .trailing) {
                    Text("\(completedSets)/\(totalSets)")
                        .font(.headline)
                        .foregroundColor(.customYellow)
                    
                    Text(totalDuration)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            
            // Краткая информация об упражнениях
            FlowLayout {
                ForEach(workout.exercises) { exercise in
                    Text(exercise.exercise.name)
                        .font(.caption)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Color.customYellow.opacity(0.2))
                        .cornerRadius(6)
                }
            }
        }
        .padding(.vertical, 4)
        .contentShape(Rectangle())
    }
}

struct WorkoutDetailView: View {
    @Environment(\.dismiss) var dismiss
    let workout: Workout
    @State private var shareData: ShareData?
    @State private var shareTrigger = false
    
    init(workout: Workout) {
        self.workout = workout
        print("DEBUG: WorkoutDetailView инициализируется с тренировкой: '\(workout.name)'")
        print("DEBUG: Количество упражнений: \(workout.exercises.count)")
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 16) {
                    // Заголовок тренировки
                    WorkoutDetailHeader(workout: workout)
                    
                    // Статистика
                    WorkoutDetailStats(workout: workout)
                    
                    // Детали упражнений
                    ForEach(workout.exercises) { exercise in
                        WorkoutDetailExercise(exercise: exercise)
                    }
                }
                .padding()
            }
            .navigationTitle("Детали тренировки")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Закрыть") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Menu {
                        Button("Поделиться текстом") {
                            shareWorkoutAsText(workout)
                        }
                        Button("Копировать в буфер") {
                            let text = generateShareText()
                            UIPasteboard.general.string = text
                        }
//                        Button("Экспорт в JSON") {
//                            shareWorkoutAsJSON(workout)
//                        }
//                        Button("Полный текст") {
//                            shareWorkoutAsFullText(workout)
//                        }
                    } label: {
                        Image(systemName: "square.and.arrow.up")
                    }
                }
            }
            .sheet(item: $shareData) { shareData in
                ShareSheet(activityItems: [shareData.fileData, shareData.textRepresentation])
            }
            .onChange(of: shareTrigger) { _ in
                // Принудительное обновление при изменении триггера
            }
        }
    }
    
    private func generateShareText() -> String {
        var text = "🏋️‍♂️ Тренировка: \(workout.name)\n"
        text += "📅 Дата: \(workout.date.formattedDate())\n"
        text += "⏱️ Время: \(workout.date.formattedTime())\n"
        text += "⏱️ Длительность: \(workout.formattedDuration)\n\n"
        
        let totalSets = workout.exercises.reduce(0) { $0 + $1.sets.count }
        let completedSets = workout.exercises.reduce(0) { total, exercise in
            total + exercise.sets.filter { $0.isCompleted }.count
        }
        
        text += "📊 Статистика: \(completedSets)/\(totalSets) подходов\n\n"
        
        for exercise in workout.exercises {
            text += "💪 \(exercise.exercise.name)\n"
            
            for (index, set) in exercise.sets.enumerated() {
                if set.isCompleted {
                    if exercise.exercise.exerciseType == .timeOnly {
                        let actualTime = set.actualTime ?? 0
                        let minutes = actualTime / 60
                        let seconds = actualTime % 60
                        let actualTimeStr = String(format: "%d:%02d", minutes, seconds)
                        
                        text += "  Подход \(index + 1): \(actualTimeStr)"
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
                        text += "  Подход \(index + 1): \(actualReps) × \(actualWeight) кг"
                        if set.targetReps != actualReps || set.targetWeight != actualWeight {
                            text += " (цель: \(set.targetReps) × \(set.targetWeight) кг)"
                        }
                        text += "\n"
                    }
                }
            }
            text += "\n"
        }
        
        return text
    }
    
    private func shareWorkoutAsText(_ workout: Workout) {
        print("DEBUG: Попытка поделиться текстом тренировки: '\(workout.name)'")
        
        let textRepresentation = generateShareText()
        
        // Создаем безопасное имя файла
        let safeName = workout.name.replacingOccurrences(of: " ", with: "_")
            .replacingOccurrences(of: "/", with: "_")
            .replacingOccurrences(of: "\\", with: "_")
            .replacingOccurrences(of: ":", with: "_")
        
        let fileName = "\(safeName)_text.txt"
        
        // Создаем данные файла
        guard let fileData = textRepresentation.data(using: .utf8) else {
            print("DEBUG: Не удалось создать данные файла")
            return
        }
        
        let shareData = ShareData(
            fileURL: URL(fileURLWithPath: ""), // Пустой URL, так как мы создаем файл в ShareSheet
            fileData: fileData,
            fileName: fileName,
            textRepresentation: textRepresentation
        )
        
        DispatchQueue.main.async {
            self.shareData = shareData
            self.shareTrigger.toggle()
        }
    }
    
    private func shareWorkoutAsJSON(_ workout: Workout) {
        print("DEBUG: Попытка поделиться JSON тренировки: '\(workout.name)'")
        
        guard let workoutData = UserDefaultsManager.shared.exportWorkout(workout) else {
            print("DEBUG: Не удалось экспортировать тренировку в JSON")
            return
        }
        
        let textRepresentation = String(data: workoutData, encoding: .utf8) ?? ""
        
        // Создаем безопасное имя файла
        let safeName = workout.name.replacingOccurrences(of: " ", with: "_")
            .replacingOccurrences(of: "/", with: "_")
            .replacingOccurrences(of: "\\", with: "_")
            .replacingOccurrences(of: ":", with: "_")
        
        let fileName = "\(safeName).json"
        
        let shareData = ShareData(
            fileURL: URL(fileURLWithPath: ""), // Пустой URL, так как мы создаем файл в ShareSheet
            fileData: workoutData,
            fileName: fileName,
            textRepresentation: textRepresentation
        )
        
        DispatchQueue.main.async {
            self.shareData = shareData
            self.shareTrigger.toggle()
        }
    }
    
    private func shareWorkoutAsFullText(_ workout: Workout) {
        print("DEBUG: Попытка поделиться полным текстом тренировки: '\(workout.name)'")
        
        let textRepresentation = UserDefaultsManager.shared.exportWorkoutAsText(workout)
        
        // Создаем безопасное имя файла
        let safeName = workout.name.replacingOccurrences(of: " ", with: "_")
            .replacingOccurrences(of: "/", with: "_")
            .replacingOccurrences(of: "\\", with: "_")
            .replacingOccurrences(of: ":", with: "_")
        
        let fileName = "\(safeName)_full.txt"
        
        // Создаем данные файла
        guard let fileData = textRepresentation.data(using: .utf8) else {
            print("DEBUG: Не удалось создать данные файла")
            return
        }
        
        let shareData = ShareData(
            fileURL: URL(fileURLWithPath: ""), // Пустой URL, так как мы создаем файл в ShareSheet
            fileData: fileData,
            fileName: fileName,
            textRepresentation: textRepresentation
        )
        
        DispatchQueue.main.async {
            self.shareData = shareData
            self.shareTrigger.toggle()
        }
    }
}



struct WorkoutDetailHeader: View {
    let workout: Workout
    
    var body: some View {
        VStack(spacing: 8) {
            Text(workout.name)
                .font(.title2)
                .fontWeight(.bold)
            
            Text(workout.date.formattedDate())
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color.customYellow.opacity(0.1))
        .cornerRadius(12)
    }
}

struct WorkoutDetailStats: View {
    let workout: Workout
    
    private var totalSets: Int {
        workout.exercises.reduce(0) { $0 + $1.sets.count }
    }
    
    private var completedSets: Int {
        workout.exercises.reduce(0) { total, exercise in
            total + exercise.sets.filter { $0.isCompleted }.count
        }
    }
    
    private var totalVolume: Int {
        workout.exercises.reduce(0) { total, exercise in
            total + exercise.sets.reduce(0) { setTotal, set in
                setTotal + (set.actualWeight ?? 0) * Int(set.actualReps ?? 0)
            }
        }
    }
    
    var body: some View {
        HStack {
            StatCard(title: "Подходы", value: "\(completedSets)/\(totalSets)", icon: "dumbbell.fill")
            StatCard(title: "Объем", value: "\(Int(totalVolume)) кг", icon: "chart.bar.fill")
        }
    }
}

struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(.customYellow)
            
            Text(value)
                .font(.headline)
                .fontWeight(.semibold)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color.customDarkGray)
        .cornerRadius(12)
    }
}

struct WorkoutDetailExercise: View {
    let exercise: WorkoutExercise
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(exercise.exercise.name)
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Spacer()
                
                let completedSets = exercise.sets.filter { $0.isCompleted }.count
                Text("\(completedSets)/\(exercise.sets.count)")
                    .font(.caption)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(completedSets == exercise.sets.count ? Color.customYellow.opacity(0.3) : Color.customYellow.opacity(0.2))
                    .cornerRadius(8)
            }
            
            ForEach(exercise.sets.indices, id: \.self) { index in
                let set = exercise.sets[index]
                if set.isCompleted {
                    WorkoutDetailSet(set: set, setIndex: index, exerciseType: exercise.exercise.exerciseType)
                }
            }
        }
        .padding()
        .background(Color.customBlack)
        .cornerRadius(12)
    }
}

struct WorkoutDetailSet: View {
    let set: ExerciseSet
    let setIndex: Int
    let exerciseType: Exercise.ExerciseType
    
    var body: some View {
        HStack {
            Text("\(setIndex + 1)")
                .font(.caption)
                .fontWeight(.semibold)
                .frame(width: 20, height: 20)
                .background(Color.customYellow)
                .foregroundColor(.black)
                .cornerRadius(10)
            
            VStack(alignment: .leading) {
                if exerciseType == .timeOnly {
                    let actualTime = set.actualTime ?? 0
                    let minutes = actualTime / 60
                    let seconds = actualTime % 60
                    let actualTimeStr = String(format: "%d:%02d", minutes, seconds)
                    
                    Text(actualTimeStr)
                        .font(.body)
                        .foregroundColor(.white)
                    
                    if set.targetTime != actualTime {
                        Text("цель: \(set.formattedTargetTime)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                } else {
                    let actualReps = set.actualReps ?? 0
                    let actualWeight = set.actualWeight ?? 0
                    Text("\(actualReps) × \(actualWeight) кг")
                        .font(.body)
                        .foregroundColor(.white)
                    
                    if set.targetReps != actualReps || set.targetWeight != actualWeight {
                        Text("цель: \(set.targetReps) × \(set.targetWeight) кг")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            }
            
            Spacer()
        }
        .padding(.vertical, 4)
    }
}

fileprivate struct ShareSheet: UIViewControllerRepresentable {
    let activityItems: [Any]
    
    func makeUIViewController(context: Context) -> UIActivityViewController {
        let controller = UIActivityViewController(activityItems: activityItems, applicationActivities: nil)
        
        // Для iPad
        if let popover = controller.popoverPresentationController {
            popover.sourceView = UIView()
            popover.sourceRect = CGRect(x: 0, y: 0, width: 0, height: 0)
            popover.permittedArrowDirections = []
        }
        
        return controller
    }
    
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}



// MARK: - Preview Helper
private func createPreviewWorkoutStore() -> WorkoutStore {
    let workoutStore = WorkoutStore()
    
    // Создаем тестовые упражнения
    let exercises = [
        Exercise(name: "Жим лежа", category: .chest, exerciseType: .repsAndWeight),
        Exercise(name: "Приседания со штангой", category: .legs, exerciseType: .repsAndWeight),
        Exercise(name: "Становая тяга", category: .back, exerciseType: .repsAndWeight),
        Exercise(name: "Жим гантелей", category: .shoulders, exerciseType: .repsAndWeight),
        Exercise(name: "Подтягивания", category: .back, exerciseType: .repsAndWeight),
        Exercise(name: "Отжимания", category: .chest, exerciseType: .repsAndWeight),
        Exercise(name: "Планка", category: .core, exerciseType: .timeOnly),
        Exercise(name: "Бег", category: .cardio, exerciseType: .timeOnly),
        Exercise(name: "Бицепс с гантелями", category: .arms, exerciseType: .repsAndWeight),
        Exercise(name: "Трицепс на блоке", category: .arms, exerciseType: .repsAndWeight),
        Exercise(name: "Жим ногами", category: .legs, exerciseType: .repsAndWeight),
        Exercise(name: "Разведение гантелей", category: .shoulders, exerciseType: .repsAndWeight),
        Exercise(name: "Скручивания", category: .core, exerciseType: .repsAndWeight),
        Exercise(name: "Велосипед", category: .cardio, exerciseType: .timeOnly)
    ]
    
    // Создаем завершенные подходы
    let completedSets = [
        ExerciseSet(
            targetReps: 10, 
            targetWeight: 50, 
            targetTime: 0,
            actualReps: 12,
            actualWeight: 50,
            actualTime: 0,
            isCompleted: true
        ),
        ExerciseSet(
            targetReps: 10, 
            targetWeight: 55, 
            targetTime: 0,
            actualReps: 10,
            actualWeight: 55,
            actualTime: 0,
            isCompleted: true
        ),
        ExerciseSet(
            targetReps: 8, 
            targetWeight: 60, 
            targetTime: 0,
            actualReps: 8,
            actualWeight: 60,
            actualTime: 0,
            isCompleted: true
        )
    ]
    
    let timeOnlySets = [
        ExerciseSet(
            targetReps: 0, 
            targetWeight: 0, 
            targetTime: 300, // 5 минут
            actualReps: 0,
            actualWeight: 0,
            actualTime: 320, // 5:20
            isCompleted: true
        )
    ]
    
    // Создаем завершенные тренировки
    let completedWorkouts = [
        Workout(
            name: "Грудь и трицепс",
            exercises: [
                WorkoutExercise(exercise: exercises[0], sets: completedSets),
                WorkoutExercise(exercise: exercises[5], sets: completedSets),
                WorkoutExercise(exercise: exercises[9], sets: completedSets)
            ],
            date: Date(),
            startTime: Date().addingTimeInterval(-3600), // 1 час назад
            endTime: Date().addingTimeInterval(-1800), // 30 минут назад
            isActive: false
        ),
        Workout(
            name: "Полная тренировка тела",
            exercises: exercises.prefix(6).map { exercise in
                WorkoutExercise(exercise: exercise, sets: completedSets)
            },
            date: Date().addingTimeInterval(-86400), // Вчера
            startTime: Date().addingTimeInterval(-90000), // 25 часов назад
            endTime: Date().addingTimeInterval(-86400), // 24 часа назад
            isActive: false
        ),
        Workout(
            name: "Кардио и пресс",
            exercises: [
                WorkoutExercise(exercise: exercises[6], sets: timeOnlySets),
                WorkoutExercise(exercise: exercises[7], sets: timeOnlySets),
                WorkoutExercise(exercise: exercises[12], sets: completedSets),
                WorkoutExercise(exercise: exercises[13], sets: timeOnlySets)
            ],
            date: Date().addingTimeInterval(-172800), // Позавчера
            startTime: Date().addingTimeInterval(-176400), // 49 часов назад
            endTime: Date().addingTimeInterval(-172800), // 48 часов назад
            isActive: false
        ),
        Workout(
            name: "Силовая тренировка ног",
            exercises: [
                WorkoutExercise(exercise: exercises[1], sets: completedSets),
                WorkoutExercise(exercise: exercises[10], sets: completedSets),
                WorkoutExercise(exercise: exercises[6], sets: timeOnlySets)
            ],
            date: Date().addingTimeInterval(-259200), // 3 дня назад
            startTime: Date().addingTimeInterval(-262800), // 73 часа назад
            endTime: Date().addingTimeInterval(-259200), // 72 часа назад
            isActive: false
        ),
        Workout(
            name: "Тренировка спины и бицепса",
            exercises: [
                WorkoutExercise(exercise: exercises[2], sets: completedSets),
                WorkoutExercise(exercise: exercises[4], sets: completedSets),
                WorkoutExercise(exercise: exercises[8], sets: completedSets),
                WorkoutExercise(exercise: exercises[9], sets: completedSets)
            ],
            date: Date().addingTimeInterval(-345600), // 4 дня назад
            startTime: Date().addingTimeInterval(-349200), // 97 часов назад
            endTime: Date().addingTimeInterval(-345600), // 96 часов назад
            isActive: false
        ),
        Workout(
            name: "Утренняя кардио",
            exercises: [
                WorkoutExercise(exercise: exercises[7], sets: timeOnlySets),
                WorkoutExercise(exercise: exercises[13], sets: timeOnlySets)
            ],
            date: Date().addingTimeInterval(-432000), // 5 дней назад
            startTime: Date().addingTimeInterval(-435600), // 121 час назад
            endTime: Date().addingTimeInterval(-432000), // 120 часов назад
            isActive: false
        )
    ]
    
    // Добавляем завершенные тренировки в store
    workoutStore.workouts = completedWorkouts
    
    return workoutStore
}

#Preview {
    WorkoutHistoryView()
        .environmentObject(createPreviewWorkoutStore())
}
