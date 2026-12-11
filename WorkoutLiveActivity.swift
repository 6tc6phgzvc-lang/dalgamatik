import ActivityKit
import WidgetKit
import SwiftUI
import AppIntents

@main
struct SetPulseWidgetBundle: WidgetBundle {
    var body: some Widget {
        WorkoutLiveActivity()
    }
}

struct WorkoutLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: WorkoutAttributes.self) { context in
            // Kilit Ekranı Görünümü
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text(context.state.currentExerciseName)
                        .font(.headline)
                        .foregroundStyle(.white)
                    Spacer()
                    Text("\(context.state.completedExercises)/\(context.state.totalExercises)")
                        .font(.caption.monospacedDigit())
                        .foregroundStyle(.gray)
                }
                
                if !context.state.isFinished {
                    SetRadioRow(completed: context.state.completedSets, total: context.state.totalSets)
                }
            }
            .padding()
            .activityBackgroundTint(.black)
            
        } dynamicIsland: { context in
            DynamicIsland {
                // Dinamik Ada Basılı Tutulunca Açılan Menü (Expanded)
                DynamicIslandExpandedRegion(.leading) {
                    Text(context.attributes.workoutTitle)
                        .font(.caption2)
                        .foregroundStyle(.gray)
                        .padding(.leading, 6)
                }
                
                DynamicIslandExpandedRegion(.trailing) {
                    Text("\(context.state.completedExercises)/\(context.state.totalExercises)")
                        .font(.caption2.monospacedDigit())
                        .foregroundStyle(.white)
                        .padding(.trailing, 6)
                }
                
                DynamicIslandExpandedRegion(.bottom) {
                    VStack(spacing: 10) {
                        Text(context.state.currentExerciseName)
                            .font(.headline)
                            .foregroundStyle(.white)
                            .lineLimit(1)
                        
                        if !context.state.isFinished {
                            SetRadioRow(completed: context.state.completedSets, total: context.state.totalSets)
                        } else {
                            Text("İdman Tamamlandı")
                                .font(.subheadline.bold())
                                .foregroundStyle(.green)
                        }
                    }
                    .padding(.vertical, 6)
                }
            } compactLeading: {
                Image(systemName: "dumbbell.fill")
                    .foregroundStyle(.white)
            } compactTrailing: {
                Text("\(context.state.completedSets)/\(context.state.totalSets)")
                    .font(.caption2.monospacedDigit())
                    .foregroundStyle(.white)
            } minimal: {
                Image(systemName: "figure.strengthtraining.traditional")
            }
        }
    }
}

struct SetRadioRow: View {
    let completed: Int
    let total: Int
    
    var body: some View {
        HStack(spacing: 10) {
            ForEach(0..<total, id: \.self) { index in
                let isChecked = index < completed
                Button(intent: CompleteSetIntent(setIndex: index)) {
                    HStack(spacing: 4) {
                        Image(systemName: isChecked ? "largecircle.fill.circle" : "circle")
                            .font(.body)
                        Text("\(index + 1)")
                            .font(.caption.bold())
                    }
                    .foregroundStyle(isChecked ? .green : .white)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(Color.white.opacity(0.14))
                    .clipShape(Capsule())
                }
                .buttonStyle(.plain)
            }
        }
    }
}