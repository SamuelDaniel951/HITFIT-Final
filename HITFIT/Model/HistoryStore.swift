import Foundation

// Daily exercise model
struct ExerciseDay: Identifiable {
  let id = UUID()                     // Unique ID for List/Identifiable use.
  var date: Date                      // The calendar day for this entry.
  var exercises: [String] = []        // Names completed on this date.

  //  exercise names  display
  var uniqueExercises: [String] {
    Array(Set(exercises)).sorted(by: <)
  }

  // Count exercise
  func countExercise(exercise: String) -> Int {
    exercises.filter { $0 == exercise }.count
  }
}

// Store for history (ObservableObject shared via @EnvironmentObject)
class HistoryStore: ObservableObject {
  // App’s main data (single source of truth). Views read via @EnvironmentObject.
  @Published var exerciseDays: [ExerciseDay] = []

  // show erroe
  @Published var loadingError = false

  // Simple error cases for load/save
  enum FileError: Error {
    case loadFailure
    case saveFailure
  }

  
  init(preview: Bool = false) {
    do {
      try load()                      // Try loading persisted history on start
    } catch {
      loadingError = true
    }
    #if DEBUG
    if preview {
      createDevData()                 // Preview-only seed data for Xcode Previews
    } else {
      // If nothing on disk yet, copy sample plist from bundle (first run).
      if exerciseDays.isEmpty {
        copyHistoryTestData()
        try? load()
      }
    }
    #endif
  }

  var dataURL: URL {
    URL.documentsDirectory
      .appendingPathComponent("history.plist")
  }

  // Load history from a binary property list file.
  func load() throws {
    guard let data = try? Data(contentsOf: dataURL) else {
      return                          // No file yet; treat as empty
    }
    do {
      // Deserialize plist -> Any
      let plistData = try PropertyListSerialization.propertyList(
        from: data,
        options: [],
        format: nil)

      // Convert to array-of-arrays we wrote earlier
      let convertedPlistData = plistData as? [[Any]] ?? []

      // Rehydrate model values
      exerciseDays = convertedPlistData.map {
        ExerciseDay(
          date: $0[1] as? Date ?? Date(),
          exercises: $0[2] as? [String] ?? [])
      }
    } catch {
      throw FileError.loadFailure
    }
  }

  // Save history as a binary property list.
  func save() throws {
    // Flatten to plist-friendly types: [id, date, [exercises]]
    let plistData = exerciseDays.map {
      [$0.id.uuidString, $0.date, $0.exercises]
    }
    do {
      let data = try PropertyListSerialization.data(
        fromPropertyList: plistData,
        format: .binary,
        options: .zero)
      try data.write(to: dataURL, options: .atomic)
    } catch {
      throw FileError.saveFailure
    }
  }

  // Record that today’s exercise was completed, then persist.

  func addDoneExercise(_ exerciseName: String) {
    let today = Date()
    if let firstDate = exerciseDays.first?.date,
       today.isSameDay(as: firstDate) {
      // If today is already the top entry, just append the exercise
      exerciseDays[0].exercises.append(exerciseName)
    } else {
      // Otherwise insert a new day at the top
      exerciseDays.insert(
        ExerciseDay(date: today, exercises: [exerciseName]),
        at: 0)
    }
    do {
      try save()                      
    } catch {
      fatalError(error.localizedDescription)
    }
  }

  // Insert an exercise for an arbitrary date, keeping days sorted descending.

  func addExercise(date: Date, exerciseName: String) {
    let exerciseDay = ExerciseDay(date: date, exercises: [exerciseName])

    // Find where this date should go relative to existing days
    if let index = exerciseDays.firstIndex(
      where: { $0.date.yearMonthDay <= date.yearMonthDay }) {
      if date.isSameDay(as: exerciseDays[index].date) {
        // Same calendar day: append into that day’s list
        exerciseDays[index].exercises.append(exerciseName)
      } else {
        // New day at the computed position
        exerciseDays.insert(exerciseDay, at: index)
      }
    } else {
      // List was empty or all were newer; append at end
      exerciseDays.append(exerciseDay)
    }
    try? save()
  }
    
  
  func copyHistoryTestData() {
    let fm = FileManager.default
    guard let bundleURL = Bundle.main.url(forResource: "history", withExtension: "plist") else { return }
    if !fm.fileExists(atPath: dataURL.path) {
      try? fm.copyItem(at: bundleURL, to: dataURL)
    }
  }
}
