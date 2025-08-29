//
//  WorkoutListView.swift
//  triza
//
//  Created by Дмитрий Алиев on 26.08.2025.
//

import SwiftUI

// MARK: - Flow Layout Helper
struct FlowLayout: Layout {
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let result = FlowResult(
            in: proposal.replacingUnspecifiedDimensions().width,
            subviews: subviews
        )
        return result.size
    }
    
    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = FlowResult(
            in: bounds.width,
            subviews: subviews
        )
        for (index, subview) in subviews.enumerated() {
            let point = result.positions[index]
            subview.place(at: CGPoint(x: point.x + bounds.minX, y: point.y + bounds.minY), proposal: .unspecified)
        }
    }
    
    struct FlowResult {
        let positions: [CGPoint]
        let size: CGSize
        
        init(in maxWidth: CGFloat, subviews: Subviews) {
            var positions: [CGPoint] = []
            var currentPosition = CGPoint.zero
            var lineHeight: CGFloat = 0
            var maxWidth = maxWidth
            
            for subview in subviews {
                let size = subview.sizeThatFits(.unspecified)
                
                if currentPosition.x + size.width > maxWidth && currentPosition.x > 0 {
                    currentPosition.x = 0
                    currentPosition.y += lineHeight + 4 // spacing
                    lineHeight = 0
                }
                
                positions.append(currentPosition)
                currentPosition.x += size.width + 8 // spacing
                lineHeight = max(lineHeight, size.height)
            }
            
            self.positions = positions
            self.size = CGSize(width: maxWidth, height: currentPosition.y + lineHeight)
        }
    }
}

struct WorkoutListView: View {
    @EnvironmentObject var workoutStore: WorkoutStore
    @EnvironmentObject var exerciseStore: ExerciseStore
    @State private var showingCreateWorkout = false
    @State private var showingImportSheet = false
    @State private var importText = ""
    @State private var showingImportAlert = false
    @State private var importAlertMessage = ""
    
    var body: some View {
        NavigationView {
            List {
                // Добавляем отладочную информацию
                let _ = print("DEBUG: WorkoutListView обновляется. Количество тренировок: \(workoutStore.createdWorkouts.count)")
                
                if workoutStore.createdWorkouts.isEmpty {
                    Section {
                        VStack(spacing: 16) {
                            Image(systemName: "dumbbell")
                                .font(.system(size: 50))
                                .foregroundColor(.gray)
                            
                            Text("Нет созданных тренировок")
                                .font(.headline)
                                .foregroundColor(.secondary)
                            
                            Text("Создайте свою первую тренировку, выбрав упражнения и указав количество подходов")
                                .font(.body)
                                .foregroundColor(.secondary)
                                .multilineTextAlignment(.center)
                            
                            Button("Создать тренировку") {
                                showingCreateWorkout = true
                            }
                            .buttonStyle(.borderedProminent)
                        }
                        .padding()
                        .frame(maxWidth: .infinity)
                    }
                } else {
                    ForEach(workoutStore.createdWorkouts) { workout in
                        WorkoutRow(workout: workout)
                    }
                    .onDelete { indexSet in
                        for index in indexSet {
                            workoutStore.deleteCreatedWorkout(workoutStore.createdWorkouts[index])
                        }
                    }
                }
            }
            .navigationTitle("Тренировки")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingCreateWorkout = true }) {
                        Image(systemName: "plus")
                    }
                }
                
                ToolbarItem(placement: .navigationBarLeading) {
                    Menu {
                        Button("Очистить все данные", role: .destructive) {
                            workoutStore.clearAllData()
                        }
                        Button("Очистить созданные тренировки") {
                            workoutStore.clearCreatedWorkouts()
                        }
                        Button("Дублировать из истории") {
                            // Здесь можно добавить выбор тренировки из истории для дублирования
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        showingImportSheet = true
                    }) {
                        Image(systemName: "square.and.arrow.down")
                    }
                }
            }
            .sheet(isPresented: $showingCreateWorkout) {
                CreateWorkoutView()
            }
            .sheet(isPresented: $showingImportSheet) {
                ImportWorkoutView(importText: $importText, onImport: importWorkout, workoutStore: workoutStore)
            }
            .alert("Импорт тренировки", isPresented: $showingImportAlert) {
                Button("OK") { }
            } message: {
                Text(importAlertMessage)
            }
        }
    }
    
    private func importWorkout() {
        guard !importText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            importAlertMessage = "Введите данные тренировки для импорта"
            showingImportAlert = true
            return
        }
        
        if workoutStore.importWorkout(from: importText) {
            importAlertMessage = "Тренировка успешно импортирована!"
            importText = ""
            showingImportSheet = false
        } else {
            importAlertMessage = "Ошибка при импорте тренировки. Проверьте формат данных."
        }
        showingImportAlert = true
    }
}

struct WorkoutRow: View {
    @EnvironmentObject var workoutStore: WorkoutStore
    let workout: Workout
    @State private var shareData: ShareData?
    @State private var shareTrigger = false
    @State private var showingEditWorkout = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                VStack(alignment: .leading) {
                    Text(workout.name)
                        .font(.headline)
                        .fontWeight(.semibold)
                    
                    HStack {
                        Text("\(workout.exercises.count) упражнений")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                
                Spacer()
                
                Text(workout.date, style: .date)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            FlowLayout {
                ForEach(workout.exercises.prefix(12)) { exercise in
                    Text(exercise.exercise.name)
                        .font(.caption)
                        .lineLimit(1)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.customYellow.opacity(0.2))
                        .cornerRadius(8)
                }
                
                if workout.exercises.count > 12 {
                    Text("+\(workout.exercises.count - 12)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.gray.opacity(0.1))
                        .cornerRadius(8)
                }
            }
            
            HStack(spacing: 12) {
                Spacer()
                
                Button(action: {
                    shareWorkout(workout)
                }) {
                    Image(systemName: "square.and.arrow.up")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.customYellow)
                        .frame(width: 40, height: 40)
                        .background(Color.customYellow.opacity(0.1))
                        .cornerRadius(8)
                }
                .buttonStyle(PlainButtonStyle())
                .allowsHitTesting(true)
                .onTapGesture {
                    // Перехватываем нажатие, чтобы предотвратить срабатывание родительского onTapGesture
                }
                
                Button(action: {
                    workoutStore.duplicateWorkout(workout)
                }) {
                    Image(systemName: "plus.square.on.square")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.customYellow)
                        .frame(width: 40, height: 40)
                        .background(Color.customYellow.opacity(0.1))
                        .cornerRadius(8)
                }
                .buttonStyle(PlainButtonStyle())
                .allowsHitTesting(true)
                .onTapGesture {
                    // Перехватываем нажатие, чтобы предотвратить срабатывание родительского onTapGesture
                }
                
                Button(action: {
                    workoutStore.startWorkout(workout)
                }) {
                    Image(systemName: "play.fill")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.white)
                        .frame(width: 40, height: 40)
                        .background(Color.customYellow)
                        .cornerRadius(8)
                }
                .buttonStyle(PlainButtonStyle())
                .allowsHitTesting(true)
                .onTapGesture {
                    // Перехватываем нажатие, чтобы предотвратить срабатывание родительского onTapGesture
                }
            }
        }
        .contentShape(Rectangle())
        .onTapGesture {
            showingEditWorkout = true
        }
        .padding(.vertical, 4)
        .sheet(item: $shareData) { shareData in
            ShareSheet(activityItems: [shareData.fileData, shareData.textRepresentation], fileName: shareData.fileName)
                .onDisappear {
                    print("DEBUG: ShareSheet закрыт")
                }
        }
        .sheet(isPresented: $showingEditWorkout) {
            EditWorkoutView(workout: workout)
        }
        .onChange(of: shareTrigger) { _ in
            // Принудительное обновление при изменении триггера
        }
    }
    
    private func shareWorkout(_ workout: Workout) {
        print("DEBUG: Попытка поделиться тренировкой: '\(workout.name)'")
        
        // Получаем данные тренировки
        guard let workoutData = UserDefaultsManager.shared.exportWorkout(workout) else {
            print("DEBUG: Не удалось экспортировать тренировку: '\(workout.name)'")
            return
        }
        
        print("DEBUG: Данные тренировки получены, размер: \(workoutData.count) байт")
        
        // Создаем текстовое представление
        let textRepresentation = UserDefaultsManager.shared.exportWorkoutAsText(workout)
        
        // Создаем безопасное имя файла (только латинские символы)
        let safeName = workout.name
            .replacingOccurrences(of: " ", with: "_")
            .replacingOccurrences(of: "/", with: "_")
            .replacingOccurrences(of: "\\", with: "_")
            .replacingOccurrences(of: ":", with: "_")
            .replacingOccurrences(of: "?", with: "_")
            .replacingOccurrences(of: "*", with: "_")
            .replacingOccurrences(of: "<", with: "_")
            .replacingOccurrences(of: ">", with: "_")
            .replacingOccurrences(of: "|", with: "_")
        
        let fileName = "\(safeName).fit"
        
        // Используем Documents директорию вместо временной
        let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        let fileURL = documentsPath.appendingPathComponent(fileName)
        
        print("DEBUG: Путь к файлу: \(fileURL.path)")
        
        // Создаем реальный файл с данными
        do {
            try workoutData.write(to: fileURL)
            print("DEBUG: Файл создан: \(fileURL.path)")
            print("DEBUG: Файл существует: \(FileManager.default.fileExists(atPath: fileURL.path))")
            print("DEBUG: Размер файла: \(try? FileManager.default.attributesOfItem(atPath: fileURL.path)[.size] ?? 0)")
        } catch {
            print("DEBUG: Ошибка при создании файла: \(error)")
            return
        }
        
        // Создаем ShareData и показываем sheet
        let newShareData = ShareData(fileURL: fileURL, fileData: workoutData, fileName: fileName, textRepresentation: textRepresentation)
        print("DEBUG: ShareData создан с ID: \(newShareData.id)")
        
        // Используем DispatchQueue.main.async для гарантии обновления UI
        DispatchQueue.main.async {
            self.shareData = newShareData
            self.shareTrigger.toggle() // Принудительное обновление
            print("DEBUG: ShareData установлен в состояние")
        }
    }
}

struct ShareData: Identifiable {
    let id = UUID()
    let fileURL: URL
    let fileData: Data
    let fileName: String
    let textRepresentation: String
}

fileprivate struct ShareSheet: UIViewControllerRepresentable {
    let activityItems: [Any]
    let fileName: String
    
    func makeUIViewController(context: Context) -> UIActivityViewController {
        print("DEBUG: ShareSheet создается с \(activityItems.count) элементами")
        for (index, item) in activityItems.enumerated() {
            print("DEBUG: Элемент \(index): \(type(of: item))")
            if let data = item as? Data {
                print("DEBUG:   - Data размер: \(data.count) байт")
            } else if let string = item as? String {
                print("DEBUG:   - String длина: \(string.count) символов")
            } else {
                print("DEBUG:   - Неизвестный тип: \(item)")
            }
        }
        
        // Создаем временный файл с правильным именем
        let tempDir = FileManager.default.temporaryDirectory
        let tempFileURL = tempDir.appendingPathComponent(fileName)
        
        // Записываем данные в файл
        if let data = activityItems.first as? Data {
            try? data.write(to: tempFileURL)
            print("DEBUG: Временный файл создан: \(tempFileURL.path)")
        }
        
        let controller = UIActivityViewController(activityItems: [tempFileURL] + Array(activityItems.dropFirst()), applicationActivities: nil)
        
        // Для iPad
        if let popover = controller.popoverPresentationController {
            popover.sourceView = UIView()
            popover.sourceRect = CGRect(x: 0, y: 0, width: 0, height: 0)
            popover.permittedArrowDirections = []
        }
        
        // Добавляем обработчик завершения
        controller.completionWithItemsHandler = { (activityType, completed, returnedItems, error) in
            print("DEBUG: ShareSheet завершен")
            if let error = error {
                print("DEBUG: Ошибка при шаринге: \(error)")
            }
            
            // Удаляем временный файл
            try? FileManager.default.removeItem(at: tempFileURL)
            print("DEBUG: Временный файл удален: \(tempFileURL.lastPathComponent)")
        }
        
        print("DEBUG: UIActivityViewController создан")
        return controller
    }
    
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {
        print("DEBUG: ShareSheet updateUIViewController вызван")
    }
}

struct ImportWorkoutView: View {
    @Binding var importText: String
    let onImport: () -> Void
    let workoutStore: WorkoutStore
    @Environment(\.dismiss) var dismiss
    @State private var showingFilePicker = false
    @State private var showingAlert = false
    @State private var alertMessage = ""
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                Text("Импорт тренировки")
                    .font(.title2)
                    .fontWeight(.semibold)
                
                Text("Выберите файл .fit (JSON) или вставьте данные тренировки:")
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
                
                Button(action: {
                    showingFilePicker = true
                }) {
                    HStack {
                        Image(systemName: "doc.badge.plus")
                        Text("Выбрать файл .fit")
                    }
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Color.customYellow.opacity(0.2))
                    .cornerRadius(12)
                }
                .padding(.horizontal)
                
                Text("или")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Text("Вставьте данные тренировки:")
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
                
                TextEditor(text: $importText)
                    .frame(minHeight: 200)
                    .padding()
                    .background(Color.customDarkGray)
                    .cornerRadius(12)
                    .padding(.horizontal)
                
                HStack {
                    Button("Отмена") {
                        dismiss()
                    }
                    .buttonStyle(.bordered)
                    
                    Button("Импортировать") {
                        onImport()
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(importText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
                
                Spacer()
            }
            .padding()
            .navigationBarHidden(true)
            .sheet(isPresented: $showingFilePicker) {
                DocumentPickerView { url in
                    handleFileImport(url)
                }
            }
            .alert("Импорт", isPresented: $showingAlert) {
                Button("OK") { }
            } message: {
                Text(alertMessage)
            }
        }
    }
    
    private func handleFileImport(_ url: URL) {
        print("DEBUG: Попытка импорта файла: \(url)")
        print("DEBUG: Путь к файлу: \(url.path)")
        print("DEBUG: Расширение файла: \(url.pathExtension)")
        print("DEBUG: URL схема: \(url.scheme ?? "nil")")
        print("DEBUG: URL хост: \(url.host ?? "nil")")
        
        // Проверяем, что файл имеет расширение .fit
        guard url.pathExtension.lowercased() == "fit" else {
            alertMessage = "Выбранный файл не является файлом тренировки (.fit). Выберите файл с расширением .fit"
            showingAlert = true
            return
        }
        
        // Проверяем, что файл существует (только для обычных локальных файлов)
        let isFileProviderFile = url.path.contains("File Provider Storage") || url.path.contains("AppGroup")
        let isICloudFile = url.path.contains("Mobile Documents") || url.path.contains("iCloud")
        
        if url.scheme == "file" && !isFileProviderFile && !isICloudFile && !FileManager.default.fileExists(atPath: url.path) {
            alertMessage = "Файл не найден: \(url.lastPathComponent). Возможно, файл был перемещен или удален."
            showingAlert = true
            return
        }
        
        if workoutStore.importWorkoutFromFile(url) {
            alertMessage = "Тренировка успешно импортирована из файла: \(url.lastPathComponent)"
            dismiss()
        } else {
            alertMessage = "Ошибка при импорте тренировки из файла: \(url.lastPathComponent). Проверьте, что файл имеет правильный формат и доступен."
        }
        showingAlert = true
    }
}

struct DocumentPickerView: UIViewControllerRepresentable {
    let onFileSelected: (URL) -> Void
    
    func makeUIViewController(context: Context) -> UIDocumentPickerViewController {
        let picker = UIDocumentPickerViewController(forOpeningContentTypes: [.json, .data, .text])
        picker.delegate = context.coordinator
        picker.allowsMultipleSelection = false
        return picker
    }
    
    func updateUIViewController(_ uiViewController: UIDocumentPickerViewController, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, UIDocumentPickerDelegate {
        let parent: DocumentPickerView
        
        init(_ parent: DocumentPickerView) {
            self.parent = parent
        }
        
        func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
            guard let url = urls.first else { return }
            print("DEBUG: DocumentPicker выбрал файл: \(url)")
            parent.onFileSelected(url)
        }
        
        func documentPickerWasCancelled(_ controller: UIDocumentPickerViewController) {
            print("DEBUG: DocumentPicker отменен")
        }
    }
}

struct CreateWorkoutView: View {
    @EnvironmentObject var workoutStore: WorkoutStore
    @EnvironmentObject var exerciseStore: ExerciseStore
    @Environment(\.dismiss) var dismiss
    
    @State private var workoutName = ""
    @State private var selectedExercises: [WorkoutExercise] = []
    @State private var showingExerciseSelector = false
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Название тренировки")) {
                    TextField("Введите название", text: $workoutName)
                }
                
                Section(header: Text("Упражнения")) {
                    if selectedExercises.isEmpty {
                        Button("Добавить упражнение") {
                            showingExerciseSelector = true
                        }
                    } else {
                        ForEach(selectedExercises.indices, id: \.self) { index in
                            WorkoutExerciseRow(
                                exercise: selectedExercises[index],
                                onDelete: {
                                    selectedExercises.remove(at: index)
                                }
                            )
                        }
                        
                        Button("Добавить еще") {
                            showingExerciseSelector = true
                        }
                    }
                }
            }
            .navigationTitle("Новая тренировка")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Отмена") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Создать") {
                        if !workoutName.isEmpty && !selectedExercises.isEmpty {
                            workoutStore.createWorkout(name: workoutName, exercises: selectedExercises)
                            dismiss()
                        }
                    }
                    .disabled(workoutName.isEmpty || selectedExercises.isEmpty)
                }
            }
            .sheet(isPresented: $showingExerciseSelector) {
                ExerciseSelectorView { exercise in
                    selectedExercises.append(exercise)
                }
            }
        }
    }
}

struct WorkoutExerciseRow: View {
    let exercise: WorkoutExercise
    let onDelete: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(exercise.exercise.name)
                    .font(.body)
                    .fontWeight(.medium)
                
                Spacer()
                
                Button(action: onDelete) {
                    Image(systemName: "trash")
                        .foregroundColor(.red)
                }
            }
            
            Text("\(exercise.sets.count) подходов")
                .font(.caption)
                .foregroundColor(.secondary)
            
            // Показываем детали подходов
            VStack(alignment: .leading, spacing: 4) {
                ForEach(exercise.sets.indices, id: \.self) { index in
                    let set = exercise.sets[index]
                                                Text("Подход \(index + 1): \(set.targetReps) × \(set.targetWeight) кг")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
            }
        }
    }
}

struct ExerciseSelectorView: View {
    @EnvironmentObject var exerciseStore: ExerciseStore
    @Environment(\.dismiss) var dismiss
    
    let onSelect: (WorkoutExercise) -> Void
    
    @State private var selectedExercise: Exercise?
    @State private var numberOfSets = AppConstants.Exercise.defaultSets
    @State private var showingSetConfiguration = false
    
    // Обновляем количество подходов при выборе упражнения
    private func updateNumberOfSets() {
        if let exercise = selectedExercise, exercise.exerciseType == .timeOnly {
            numberOfSets = 1
        } else {
            numberOfSets = AppConstants.Exercise.defaultSets
        }
    }
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Выберите упражнение")) {
                    ForEach(Exercise.ExerciseCategory.allCases, id: \.self) { category in
                        DisclosureGroup(category.rawValue) {
                            ForEach(exerciseStore.getExercisesByCategory(category)) { exercise in
                                Button(action: { 
                                    selectedExercise = exercise
                                    updateNumberOfSets()
                                }) {
                                    HStack {
                                        Text(exercise.name)
                                            .foregroundColor(.primary)
                                        
                                        Spacer()
                                        
                                        if selectedExercise?.id == exercise.id {
                                            Image(systemName: "checkmark")
                                                .foregroundColor(.customYellow)
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
                
                if selectedExercise != nil {
                    Section(header: Text("Настройки подходов")) {
                        Stepper("Количество подходов: \(numberOfSets)", value: $numberOfSets, in: 1...AppConstants.Exercise.maxSets)
                        
                        Button("Настроить подходы детально") {
                            showingSetConfiguration = true
                        }
                        .foregroundColor(.customYellow)
                    }
                }
            }
            .navigationTitle("Выбор упражнения")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Отмена") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Добавить") {
                        if let exercise = selectedExercise {
                            showingSetConfiguration = true
                        }
                    }
                    .disabled(selectedExercise == nil)
                }
            }
            .sheet(isPresented: $showingSetConfiguration) {
                if let exercise = selectedExercise {
                    SetConfigurationView(
                        exercise: exercise,
                        numberOfSets: numberOfSets,
                        onComplete: { sets in
                            let workoutExercise = WorkoutExercise(exercise: exercise, sets: sets)
                            onSelect(workoutExercise)
                            dismiss()
                        }
                    )
                }
            }
        }
    }
}

struct SetConfigurationView: View {
    @Environment(\.dismiss) var dismiss
    let exercise: Exercise
    let numberOfSets: Int
    let onComplete: ([ExerciseSet]) -> Void
    let existingSets: [ExerciseSet]?
    
    @State private var sets: [ExerciseSet] = []
    
    init(exercise: Exercise, numberOfSets: Int, onComplete: @escaping ([ExerciseSet]) -> Void, existingSets: [ExerciseSet]? = nil) {
        self.exercise = exercise
        self.numberOfSets = numberOfSets
        self.onComplete = onComplete
        self.existingSets = existingSets
    }
        
            private func resetAllSets() {
            sets = (0..<numberOfSets).map { _ in
                if exercise.exerciseType == .timeOnly {
                    ExerciseSet(
                        targetReps: 0,
                        targetWeight: 0,
                        targetTime: AppConstants.Exercise.defaultTime
                    )
                } else {
                    ExerciseSet(
                        targetReps: AppConstants.Exercise.defaultReps,
                        targetWeight: AppConstants.Exercise.defaultWeight,
                        targetTime: AppConstants.Exercise.defaultTime
                    )
                }
            }
        }
    
    var body: some View {
        NavigationView {
            List {
                Section(header: Text("Настройка подходов для \(exercise.name)")) {
                    ForEach(sets.indices, id: \.self) { index in
                        SetConfigurationRow(
                            setIndex: index,
                            set: $sets[index],
                            previousSet: index > 0 ? sets[index - 1] : nil,
                            exerciseType: exercise.exerciseType
                        )
                    }
                }
            }
            .navigationTitle("Настройка подходов")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Отмена") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Готово") {
                        onComplete(sets)
                        dismiss()
                    }
                    .disabled(sets.isEmpty)
                }
                
                ToolbarItem(placement: .primaryAction) {
                    Menu {
                        Button("Сбросить все") {
                            resetAllSets()
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                    }
                }
            }
            .onAppear {
                if let existingSets = existingSets {
                    // Используем существующие подходы при редактировании
                    sets = existingSets
                } else {
                    // Инициализируем подходы с дефолтными значениями для новых упражнений
                    sets = (0..<numberOfSets).map { _ in
                        if exercise.exerciseType == .timeOnly {
                            ExerciseSet(
                                targetReps: 0,
                                targetWeight: 0,
                                targetTime: AppConstants.Exercise.defaultTime
                            )
                        } else {
                            ExerciseSet(
                                targetReps: AppConstants.Exercise.defaultReps,
                                targetWeight: AppConstants.Exercise.defaultWeight,
                                targetTime: AppConstants.Exercise.defaultTime
                            )
                        }
                    }
                }
            }
        }
    }
}

struct SetConfigurationRow: View {
    let setIndex: Int
    @Binding var set: ExerciseSet
    let previousSet: ExerciseSet?
    let exerciseType: Exercise.ExerciseType
    
    @State private var showingTimePicker = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Подход \(setIndex + 1)")
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Spacer()
                
                if let previousSet = previousSet {
                    Button("Копировать предыдущий") {
                        set.targetReps = previousSet.targetReps
                        set.targetWeight = previousSet.targetWeight
                        set.targetTime = previousSet.targetTime
                    }
                    .font(.caption)
                    .foregroundColor(.customYellow)
                }
            }
            
            if exerciseType == .repsAndWeight {
                HStack {
                    VStack(alignment: .leading) {
                        Text("Повторения")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        HStack {
                            Button(action: {
                                if set.targetReps > 1 {
                                    set.targetReps -= 1
                                }
                            }) {
                                Image(systemName: "minus.circle.fill")
                                    .foregroundColor(.customYellow)
                                    .font(.title2)
                            }
                            .buttonStyle(PlainButtonStyle())
                            
                            Text("\(set.targetReps)")
                                .font(.headline)
                                .fontWeight(.semibold)
                                .frame(minWidth: 40)
                                .foregroundColor(.white)
                            
                            Button(action: {
                                if set.targetReps < AppConstants.Exercise.maxReps {
                                    set.targetReps += 1
                                }
                            }) {
                                Image(systemName: "plus.circle.fill")
                                    .foregroundColor(.customYellow)
                                    .font(.title2)
                            }
                            .buttonStyle(PlainButtonStyle())
                        }
                    }
                    
                    Spacer()
                    
                    VStack(alignment: .leading) {
                        Text("Вес (кг)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        HStack {
                            SelectableTextField(
                                placeholder: "Вес",
                                value: $set.targetWeight,
                                format: .number
                            )
                            .keyboardType(.numberPad)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                            .frame(width: 80)
                            
                            Text("кг")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                }
            } else if exerciseType == .timeOnly {
                VStack(alignment: .leading) {
                    Text("Время выполнения")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    HStack {
                        Text(set.formattedTargetTime)
                            .font(.headline)
                            .fontWeight(.semibold)
                            .foregroundColor(.white)
                        
                        Spacer()
                        
                        Button("Изменить") {
                            // Показываем пикер времени
                            showingTimePicker = true
                        }
                        .foregroundColor(.customYellow)
                        .font(.caption)
                    }
                }
                .sheet(isPresented: $showingTimePicker) {
                    TimePickerView(targetTime: $set.targetTime)
                }
            }
        }
        .padding(.vertical, 8)
    }
}

struct TimePickerView: View {
    @Environment(\.dismiss) var dismiss
    @Binding var targetTime: Int
    
    @State private var selectedMinutes: Int
    @State private var selectedSeconds: Int
    
    init(targetTime: Binding<Int>) {
        self._targetTime = targetTime
        let minutes = targetTime.wrappedValue / 60
        let seconds = targetTime.wrappedValue % 60
        self._selectedMinutes = State(initialValue: minutes)
        self._selectedSeconds = State(initialValue: seconds)
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                Text("Выберите время")
                    .font(.title2)
                    .fontWeight(.semibold)
                    .padding(.top)
                
                HStack(spacing: 20) {
                    VStack {
                        Text("Минуты")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        Picker("Минуты", selection: $selectedMinutes) {
                            ForEach(0..<61, id: \.self) { minute in
                                Text("\(minute)").tag(minute)
                            }
                        }
                        .pickerStyle(WheelPickerStyle())
                        .frame(width: 100, height: 150)
                    }
                    
                    VStack {
                        Text("Секунды")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        Picker("Секунды", selection: $selectedSeconds) {
                            ForEach(0..<60, id: \.self) { second in
                                Text(String(format: "%02d", second)).tag(second)
                            }
                        }
                        .pickerStyle(WheelPickerStyle())
                        .frame(width: 100, height: 150)
                    }
                }
                
                Text("Выбранное время: \(selectedMinutes):\(String(format: "%02d", selectedSeconds))")
                    .font(.headline)
                    .foregroundColor(.customYellow)
                
                Spacer()
            }
            .navigationTitle("Настройка времени")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Отмена") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Готово") {
                        targetTime = selectedMinutes * 60 + selectedSeconds
                        dismiss()
                    }
                }
            }
        }
    }
}

struct SelectableTextField: UIViewRepresentable {
    let placeholder: String
    @Binding var value: Int
    let format: FloatingPointFormatStyle<Double>
    
    func makeUIView(context: Context) -> UITextField {
        let textField = UITextField()
        textField.placeholder = placeholder
        textField.keyboardType = .numberPad
        textField.borderStyle = .roundedRect
        textField.delegate = context.coordinator
        textField.addTarget(context.coordinator, action: #selector(Coordinator.textFieldDidChange), for: .editingChanged)
        return textField
    }
    
    func updateUIView(_ uiView: UITextField, context: Context) {
        uiView.text = String(value)
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, UITextFieldDelegate {
        let parent: SelectableTextField
        
        init(_ parent: SelectableTextField) {
            self.parent = parent
        }
        
        func textFieldDidBeginEditing(_ textField: UITextField) {
            // Выделяем весь текст при начале редактирования
            DispatchQueue.main.async {
                textField.selectAll(nil)
            }
        }
        
        @objc func textFieldDidChange(_ textField: UITextField) {
            if let text = textField.text {
                if text.isEmpty {
                    // Если поле пустое, устанавливаем минимальное значение
                    parent.value = 1
                    textField.text = "1"
                } else if let intValue = Int(text) {
                    // Ограничиваем значение в допустимых пределах
                    let clampedValue = max(1, min(intValue, AppConstants.Exercise.maxWeight))
                    parent.value = clampedValue
                    
                    // Обновляем текст, если значение было ограничено
                    if clampedValue != intValue {
                        textField.text = String(clampedValue)
                    }
                }
            }
        }
        
        func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
            // Разрешаем только цифры
            let allowedCharacters = CharacterSet.decimalDigits
            let characterSet = CharacterSet(charactersIn: string)
            return allowedCharacters.isSuperset(of: characterSet)
        }
    }
}

struct EditWorkoutView: View {
    @EnvironmentObject var workoutStore: WorkoutStore
    @Environment(\.dismiss) var dismiss
    let workout: Workout
    
    @State private var workoutName: String
    @State private var exercises: [WorkoutExercise]
    @State private var showingAddExercise = false
    
    init(workout: Workout) {
        self.workout = workout
        self._workoutName = State(initialValue: workout.name)
        self._exercises = State(initialValue: workout.exercises)
    }
    
    var body: some View {
        NavigationView {
            List {
                Section(header: Text("Название тренировки")) {
                    TextField("Название тренировки", text: $workoutName)
                }
                
                Section(header: Text("Упражнения")) {
                    ForEach(exercises.indices, id: \.self) { index in
                        EditExerciseRow(
                            exercise: $exercises[index],
                            onDelete: {
                                exercises.remove(at: index)
                            }
                        )
                    }
                    .onMove { from, to in
                        exercises.move(fromOffsets: from, toOffset: to)
                    }
                    
                    Button("Добавить упражнение") {
                        showingAddExercise = true
                    }
                    .foregroundColor(.customYellow)
                }
            }
            .navigationTitle("Редактирование тренировки")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Отмена") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Сохранить") {
                        saveWorkout()
                    }
                    .disabled(workoutName.isEmpty || exercises.isEmpty)
                }
                
                ToolbarItem(placement: .primaryAction) {
                    EditButton()
                }
            }
            .sheet(isPresented: $showingAddExercise) {
                AddExerciseToWorkoutView { newExercise in
                    exercises.append(newExercise)
                }
            }
        }
    }
    
    private func saveWorkout() {
        var updatedWorkout = workout
        updatedWorkout.name = workoutName
        updatedWorkout.exercises = exercises
        
        workoutStore.updateCreatedWorkout(updatedWorkout)
        dismiss()
    }
}

struct EditExerciseRow: View {
    @Binding var exercise: WorkoutExercise
    let onDelete: () -> Void
    
    @State private var showingSetConfiguration = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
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
                
                Button("Изменить подходы") {
                    showingSetConfiguration = true
                }
                .font(.caption)
                .foregroundColor(.customYellow)
            }
            
            HStack {
                ForEach(exercise.sets.prefix(3)) { set in
                    if exercise.exercise.exerciseType == .timeOnly {
                        Text(set.formattedTargetTime)
                            .font(.caption)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Color.customYellow.opacity(0.2))
                            .cornerRadius(6)
                    } else {
                        Text("\(set.targetReps) × \(set.targetWeight) кг")
                            .font(.caption)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Color.customYellow.opacity(0.2))
                            .cornerRadius(6)
                    }
                }
                
                if exercise.sets.count > 3 {
                    Text("+\(exercise.sets.count - 3)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding(.vertical, 4)
        .swipeActions(edge: .trailing) {
            Button("Удалить", role: .destructive) {
                onDelete()
            }
        }
        .sheet(isPresented: $showingSetConfiguration) {
            SetConfigurationView(
                exercise: exercise.exercise,
                numberOfSets: exercise.sets.count,
                onComplete: { sets in
                    exercise.sets = sets
                },
                existingSets: exercise.sets
            )
        }
    }
}

struct AddExerciseToWorkoutView: View {
    @EnvironmentObject var exerciseStore: ExerciseStore
    @Environment(\.dismiss) var dismiss
    
    let onAdd: (WorkoutExercise) -> Void
    
    @State private var selectedExercise: Exercise?
    @State private var numberOfSets = AppConstants.Exercise.defaultSets
    @State private var showingSetConfiguration = false
    
    // Обновляем количество подходов при выборе упражнения
    private func updateNumberOfSets() {
        if let exercise = selectedExercise, exercise.exerciseType == .timeOnly {
            numberOfSets = 1
        } else {
            numberOfSets = AppConstants.Exercise.defaultSets
        }
    }
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Выберите упражнение")) {
                    ForEach(Exercise.ExerciseCategory.allCases, id: \.self) { category in
                        DisclosureGroup(category.rawValue) {
                            ForEach(exerciseStore.getExercisesByCategory(category)) { exercise in
                                Button(action: { 
                                    selectedExercise = exercise
                                    updateNumberOfSets()
                                }) {
                                    HStack {
                                        Text(exercise.name)
                                            .foregroundColor(.primary)
                                        
                                        Spacer()
                                        
                                        if selectedExercise?.id == exercise.id {
                                            Image(systemName: "checkmark")
                                                .foregroundColor(.customYellow)
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
                
                if selectedExercise != nil {
                    Section(header: Text("Настройки подходов")) {
                        Stepper("Количество подходов: \(numberOfSets)", value: $numberOfSets, in: 1...AppConstants.Exercise.maxSets)
                        
                        Button("Настроить подходы детально") {
                            showingSetConfiguration = true
                        }
                        .foregroundColor(.customYellow)
                    }
                }
            }
            .navigationTitle("Добавить упражнение")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Отмена") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Добавить") {
                        if let exercise = selectedExercise {
                            showingSetConfiguration = true
                        }
                    }
                    .disabled(selectedExercise == nil)
                }
            }
            .sheet(isPresented: $showingSetConfiguration) {
                if let exercise = selectedExercise {
                    SetConfigurationView(
                        exercise: exercise,
                        numberOfSets: numberOfSets,
                        onComplete: { sets in
                            let workoutExercise = WorkoutExercise(exercise: exercise, sets: sets)
                            onAdd(workoutExercise)
                            dismiss()
                        }
                    )
                }
            }
        }
    }
}

#Preview {
    let workoutStore = WorkoutStore()
    let exerciseStore = ExerciseStore()
    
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
    
    // Создаем тестовые подходы
    func createSets(for exercise: Exercise) -> [ExerciseSet] {
        if exercise.exerciseType == .timeOnly {
            return [ExerciseSet(targetReps: 0, targetWeight: 0, targetTime: 300)] // 5 минут
        } else {
            return [
                ExerciseSet(targetReps: 10, targetWeight: 50, targetTime: 0),
                ExerciseSet(targetReps: 10, targetWeight: 55, targetTime: 0),
                ExerciseSet(targetReps: 8, targetWeight: 60, targetTime: 0)
            ]
        }
    }
    
    // Создаем тестовые тренировки
    let testWorkouts = [
        Workout(
            name: "Грудь и трицепс",
            exercises: [
                WorkoutExercise(exercise: exercises[0], sets: createSets(for: exercises[0])),
                WorkoutExercise(exercise: exercises[5], sets: createSets(for: exercises[5])),
                WorkoutExercise(exercise: exercises[9], sets: createSets(for: exercises[9]))
            ],
            date: Date()
        ),
        Workout(
            name: "Полная тренировка тела",
            exercises: exercises.prefix(8).map { exercise in
                WorkoutExercise(exercise: exercise, sets: createSets(for: exercise))
            },
            date: Date().addingTimeInterval(-86400) // Вчера
        ),
        Workout(
            name: "Кардио и пресс",
            exercises: [
                WorkoutExercise(exercise: exercises[6], sets: createSets(for: exercises[6])),
                WorkoutExercise(exercise: exercises[7], sets: createSets(for: exercises[7])),
                WorkoutExercise(exercise: exercises[12], sets: createSets(for: exercises[12])),
                WorkoutExercise(exercise: exercises[13], sets: createSets(for: exercises[13]))
            ],
            date: Date().addingTimeInterval(-172800) // Позавчера
        ),
        Workout(
            name: "Силовая тренировка ног",
            exercises: [
                WorkoutExercise(exercise: exercises[1], sets: createSets(for: exercises[1])),
                WorkoutExercise(exercise: exercises[10], sets: createSets(for: exercises[10])),
                WorkoutExercise(exercise: exercises[6], sets: createSets(for: exercises[6]))
            ],
            date: Date().addingTimeInterval(-259200) // 3 дня назад
        ),
        Workout(
            name: "Тренировка спины и бицепса",
            exercises: [
                WorkoutExercise(exercise: exercises[2], sets: createSets(for: exercises[2])),
                WorkoutExercise(exercise: exercises[4], sets: createSets(for: exercises[4])),
                WorkoutExercise(exercise: exercises[8], sets: createSets(for: exercises[8])),
                WorkoutExercise(exercise: exercises[9], sets: createSets(for: exercises[9]))
            ],
            date: Date().addingTimeInterval(-345600) // 4 дня назад
        )
    ]
    
    // Добавляем тренировки в store
    workoutStore.createdWorkouts = testWorkouts
    
    return WorkoutListView()
        .environmentObject(workoutStore)
        .environmentObject(exerciseStore)
}
