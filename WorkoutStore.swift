import Foundation
import ActivityKit

struct ExerciseItem: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var name: String
    var totalSets: Int
    var completedSets: Int = 0
    
    var isDone: Bool {
        completedSets >= totalSets
    }
}

struct WorkoutAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        var currentExerciseName: String
        var completedSets: Int
        var totalSets: Int
        var completedExercises: Int
        var totalExercises: Int
        var isFinished: Bool
    }
    var workoutTitle: String
}

final class WorkoutStore {
    static let shared = WorkoutStore()
    private let defaults = UserDefaults(suiteName: "group.com.setpulse.shared")
    private let key = "todays_workout_items"
    
    func load() -> [ExerciseItem] {
        guard let data = defaults?.data(forKey: key),
              let items = try? JSONDecoder().decode([ExerciseItem].self, from: data) else {
            return []
        }
        return items
    }
    
    func save(_ items: [ExerciseItem]) {
        if let data = try? JSONEncoder().encode(items) {
            defaults?.set(data, forKey: key)
        }
    }
    
    func currentContentState(from items: [ExerciseItem]) -> WorkoutAttributes.ContentState {
        let doneCount = items.filter { $0.isDone }.count
        if let active = items.first(where: { !$0.isDone }) {
            return WorkoutAttributes.ContentState(
                currentExerciseName: active.name,
                completedSets: active.completedSets,
                totalSets: active.totalSets,
                completedExercises: doneCount,
                totalExercises: items.count,
                isFinished: false
            )
        } else {
            return WorkoutAttributes.ContentState(
                currentExerciseName: "İdman Tamamlandı",
                completedSets: 0,
                totalSets: 0,
                completedExercises: items.count,
                totalExercises: items.count,
                isFinished: true
            )
        }
    }
}