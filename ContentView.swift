import SwiftUI
import ActivityKit

struct ContentView: View {
    @State private var items: [ExerciseItem] = WorkoutStore.shared.load()
    @State private var newName: String = ""
    @State private var newSets: Int = 3
    @State private var isLiveActive: Bool = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.black.ignoresSafeArea()
                
                VStack(spacing: 16) {
                    // Yeni Hareket Ekleme
                    HStack(spacing: 10) {
                        TextField("Hareket (örn: Bench Press)", text: $newName)
                            .padding(10)
                            .background(Color(white: 0.14))
                            .cornerRadius(10)
                            .foregroundStyle(.white)
                        
                        Stepper("", value: $newSets, in: 1...8)
                            .labelsHidden()
                        
                        Text("\(newSets) Set")
                            .font(.subheadline.bold())
                            .foregroundStyle(.white)
                            .frame(width: 48)
                        
                        Button {
                            let trimmed = newName.trimmingCharacters(in: .whitespaces)
                            guard !trimmed.isEmpty else { return }
                            items.append(ExerciseItem(name: trimmed, totalSets: newSets))
                            newName = ""
                            saveAndSync()
                        } label: {
                            Image(systemName: "plus.circle.fill")
                                .font(.title2)
                                .foregroundStyle(.white)
                        }
                    }
                    .padding(.horizontal)
                    
                    // Hareket ve Set Listesi (Radio Button Usulü)
                    List {
                        ForEach($items) { $item in
                            VStack(alignment: .leading, spacing: 12) {
                                HStack {
                                    Text(item.name)
                                        .font(.headline)
                                        .foregroundStyle(item.isDone ? .gray : .white)
                                        .strikethrough(item.isDone)
                                    Spacer()
                                    Text("\(item.completedSets)/\(item.totalSets)")
                                        .font(.caption.monospacedDigit())
                                        .foregroundStyle(.gray)
                                }
                                
                                HStack(spacing: 14) {
                                    ForEach(0..<item.totalSets, id: \.self) { idx in
                                        let checked = idx < item.completedSets
                                        Button {
                                            item.completedSets = checked ? idx : idx + 1
                                            saveAndSync()
                                        } label: {
                                            HStack(spacing: 4) {
                                                Image(systemName: checked ? "largecircle.fill.circle" : "circle")
                                                    .font(.title3)
                                                Text("\(idx + 1)")
                                                    .font(.caption.bold())
                                            }
                                            .foregroundStyle(checked ? .green : .white.opacity(0.85))
                                            .padding(.horizontal, 10)
                                            .padding(.vertical, 6)
                                            .background(Color.white.opacity(0.08))
                                            .clipShape(Capsule())
                                        }
                                        .buttonStyle(.plain)
                                    }
                                }
                            }
                            .padding(.vertical, 4)
                            .listRowBackground(Color(white: 0.09))
                        }
                        .onDelete { indexSet in
                            items.remove(atOffsets: indexSet)
                            saveAndSync()
                        }
                    }
                    .scrollContentBackground(.hidden)
                    
                    // Alt Kontrol Butonları
                    HStack(spacing: 12) {
                        Button {
                            for i in items.indices {
                                items[i].completedSets = 0
                            }
                            saveAndSync()
                        } label: {
                            Image(systemName: "arrow.counterclockwise")
                                .font(.headline)
                                .padding()
                                .background(Color(white: 0.15))
                                .foregroundStyle(.white)
                                .clipShape(RoundedRectangle(cornerRadius: 14))
                        }
                        
                        Button {
                            toggleLiveActivity()
                        } label: {
                            Text(isLiveActive ? "Dynamic Island'ı Kapat" : "Dynamic Island'da Başlat")
                                .font(.headline)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(isLiveActive ? Color.red.opacity(0.85) : Color.white)
                                .foregroundStyle(isLiveActive ? .white : .black)
                                .clipShape(RoundedRectangle(cornerRadius: 14))
                        }
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 8)
                }
            }
            .navigationTitle("SetPulse")
            .onAppear {
                items = WorkoutStore.shared.load()
                isLiveActive = !Activity<WorkoutAttributes>.activities.isEmpty
            }
            .onReceive(NotificationCenter.default.publisher(for: UIApplication.willEnterForegroundNotification)) { _ in
                items = WorkoutStore.shared.load()
            }
        }
    }
    
    private func saveAndSync() {
        WorkoutStore.shared.save(items)
        let state = WorkoutStore.shared.currentContentState(from: items)
        Task {
            for activity in Activity<WorkoutAttributes>.activities {
                await activity.update(ActivityContent(state: state, staleDate: nil))
            }
        }
    }
    
    private func toggleLiveActivity() {
        if isLiveActive {
            Task {
                for activity in Activity<WorkoutAttributes>.activities {
                    await activity.end(nil, dismissalPolicy: .immediate)
                }
                isLiveActive = false
            }
        } else {
            guard ActivityAuthorizationInfo().areActivitiesEnabled, !items.isEmpty else { return }
            let attributes = WorkoutAttributes(workoutTitle: "İdman")
            let state = WorkoutStore.shared.currentContentState(from: items)
            do {
                _ = try Activity.request(attributes: attributes, content: ActivityContent(state: state, staleDate: nil))
                isLiveActive = true
            } catch {
                print("Live Activity hatası: \(error)")
            }
        }
    }
}