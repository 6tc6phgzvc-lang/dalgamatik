import AppIntents
import ActivityKit

struct CompleteSetIntent: LiveActivityIntent {
    static var title: LocalizedStringResource = "Seti Tamamla"
    
    @Parameter(title: "Set İndeksi")
    var setIndex: Int
    
    init() {
        self.setIndex = 0
    }
    
    init(setIndex: Int) {
        self.setIndex = setIndex
    }
    
    func perform() async throws -> some IntentResult {
        var items = WorkoutStore.shared.load()
        
        if let activeIndex = items.firstIndex(where: { !$0.isDone }) {
            if setIndex < items[activeIndex].completedSets {
                items[activeIndex].completedSets = setIndex
            } else {
                items[activeIndex].completedSets = min(setIndex + 1, items[activeIndex].totalSets)
            }
            WorkoutStore.shared.save(items)
            
            let newState = WorkoutStore.shared.currentContentState(from: items)
            for activity in Activity<WorkoutAttributes>.activities {
                await activity.update(ActivityContent(state: newState, staleDate: nil))
            }
        }
        return .result()
    }
}