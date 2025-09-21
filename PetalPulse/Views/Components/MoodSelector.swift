import SwiftUI

struct MoodSelector: View {
    @Binding var selectedMood: Int
    @State private var dragOffset: CGFloat = 0
    
    private let moods = [-2, -1, 0, 1, 2]
    private let spacing: CGFloat = 60
    
    var body: some View {
        VStack(spacing: 24) {
            moodScale
            moodDescription
        }
    }
    
    private var moodScale: some View {
        HStack(spacing: spacing) {
            ForEach(moods, id: \.self) { mood in
                MoodIcon(
                    mood: mood,
                    isSelected: selectedMood == mood,
                    onTap: {
                        withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
                            selectedMood = mood
                        }
                    }
                )
                .moodAccessibility(mood, isSelected: selectedMood == mood)
            }
        }
        .padding(.horizontal, 20)
    }
    
    private var moodDescription: some View {
        VStack(spacing: 8) {
            Typography.title2(MoodEntry(mood: selectedMood, date: Date()).description)
            Typography.caption("Tap an emoji to select your mood")
                .foregroundColor(ColorPalette.secondaryText)
        }
    }
}

struct MoodIcon: View {
    let mood: Int
    let isSelected: Bool
    let onTap: () -> Void
    
    @State private var isPressed = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    
    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 8) {
                Text(MoodEntry(mood: mood, date: Date()).emoji)
                    .font(.system(size: isSelected ? 50 : 40))
                    .scaleEffect(isPressed ? 0.9 : 1.0)
                
                if isSelected {
                    Circle()
                        .fill(ColorPalette.moodColor(for: mood))
                        .frame(width: 8, height: 8)
                        .transition(.scale.combined(with: .opacity))
                }
            }
            .frame(width: 60, height: 80)
            .background {
                if isSelected {
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(ColorPalette.moodColor(for: mood).opacity(0.1))
                        .overlay {
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .stroke(ColorPalette.moodColor(for: mood).opacity(0.3), lineWidth: 2)
                        }
                        .transition(.scale.combined(with: .opacity))
                }
            }
        }
        .buttonStyle(PlainButtonStyle())
        .scaleEffect(isSelected ? 1.1 : 1.0)
        .onLongPressGesture(
            minimumDuration: 0,
            maximumDistance: .infinity,
            pressing: { pressing in
                if !reduceMotion {
                    withAnimation(.easeInOut(duration: 0.1)) {
                        isPressed = pressing
                    }
                }
            },
            perform: {}
        )
        .animation(.spring(response: 0.4, dampingFraction: 0.7), value: isSelected)
    }
}

struct MoodTrendView: View {
    let moodHistory: [MoodEntry]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Typography.title2("Mood Trend")
            
            if moodHistory.isEmpty {
                Typography.bodySecondary("No mood data yet")
            } else {
                HStack(spacing: 4) {
                    ForEach(Array(moodHistory.suffix(7).enumerated()), id: \.offset) { index, entry in
                        VStack(spacing: 4) {
                            RoundedRectangle(cornerRadius: 2)
                                .fill(ColorPalette.moodColor(for: entry.mood))
                                .frame(width: 8, height: CGFloat(max(8, (entry.mood + 3) * 8)))
                                .animation(.easeInOut.delay(Double(index) * 0.1), value: entry.mood)
                            
                            Typography.caption(dayOfWeek(for: entry.date))
                                .font(.system(size: 8))
                        }
                    }
                }
                .frame(height: 60)
                
                Typography.caption("Last 7 days")
                    .foregroundColor(ColorPalette.secondaryText)
            }
        }
    }
    
    private func dayOfWeek(for date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "E"
        return formatter.string(from: date)
    }
}

#Preview {
    VStack(spacing: 40) {
        MoodSelector(selectedMood: .constant(1))
        
        MoodTrendView(moodHistory: [
            MoodEntry(mood: -1, date: Calendar.current.date(byAdding: .day, value: -6, to: Date())!),
            MoodEntry(mood: 0, date: Calendar.current.date(byAdding: .day, value: -5, to: Date())!),
            MoodEntry(mood: 1, date: Calendar.current.date(byAdding: .day, value: -4, to: Date())!),
            MoodEntry(mood: 2, date: Calendar.current.date(byAdding: .day, value: -3, to: Date())!),
            MoodEntry(mood: 1, date: Calendar.current.date(byAdding: .day, value: -2, to: Date())!),
            MoodEntry(mood: 0, date: Calendar.current.date(byAdding: .day, value: -1, to: Date())!),
            MoodEntry(mood: 1, date: Date())
        ])
    }
    .padding()
}