import SwiftUI
import WidgetKit

struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var userPreferences = UserPreferences.shared
    @State private var openAIService = OpenAIService.shared
    @State private var sharedDataManager = SharedDataManager.shared
    
    @State private var tempApiKey = ""
    @State private var showingApiKeyAlert = false
    @State private var showingClearCacheAlert = false
    
    var body: some View {
        NavigationStack {
            List {
                personalSection
                preferencesSection
                apiSection
                advancedSection
                aboutSection
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
        .alert("API Key", isPresented: $showingApiKeyAlert) {
            TextField("Enter OpenAI API Key", text: $tempApiKey)
                .textContentType(.password)
            Button("Save") {
                openAIService.setApiKey(tempApiKey)
                tempApiKey = ""
            }
            Button("Cancel", role: .cancel) {
                tempApiKey = ""
            }
        } message: {
            Text("Enter your OpenAI API key to generate personalized affirmations")
        }
        .alert("Clear Cache", isPresented: $showingClearCacheAlert) {
            Button("Clear", role: .destructive) {
                sharedDataManager.clearCache()
            }
            Button("Cancel", role: .cancel) { }
        } message: {
            Text("This will remove all cached affirmations and require regeneration")
        }
    }
    
    private var personalSection: some View {
        Section("Personal") {
            HStack {
                Typography.body("Name")
                Spacer()
                TextField("Your name", text: $userPreferences.userName)
                    .multilineTextAlignment(.trailing)
                    .textFieldStyle(PlainTextFieldStyle())
            }
            
            NavigationLink(destination: ThemeSelectorView()) {
                HStack {
                    Typography.body("Preferred Theme")
                    Spacer()
                    HStack(spacing: 8) {
                        Image(systemName: userPreferences.selectedTheme.icon)
                            .foregroundColor(ColorPalette.themeColor(for: userPreferences.selectedTheme))
                        Typography.bodySecondary(userPreferences.selectedTheme.rawValue)
                    }
                }
            }
            
            NavigationLink(destination: ToneSettingsView()) {
                HStack {
                    Typography.body("Tone Settings")
                    Spacer()
                    Typography.bodySecondary("Customize")
                }
            }
            
            NavigationLink(destination: MoodHistoryView()) {
                HStack {
                    Typography.body("Mood History")
                    Spacer()
                    Typography.bodySecondary("\(userPreferences.dailyMoodHistory.count) entries")
                }
            }
        }
    }
    
    private var preferencesSection: some View {
        Section("Preferences") {
            Toggle(isOn: $userPreferences.isPoeticModeEnabled) {
                VStack(alignment: .leading, spacing: 4) {
                    Typography.body("Poetic Mode")
                    Typography.caption("Generate longer, more artistic affirmations")
                }
            }
            .tint(ColorPalette.primaryAction)
            .disabled(!openAIService.hasApiKey)
        }
    }
    
    private var apiSection: some View {
        Section("AI Generation") {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Typography.body("OpenAI API Key")
                    Typography.caption(openAIService.hasApiKey ? "Configured" : "Required for generation")
                }
                Spacer()
                Button(openAIService.hasApiKey ? "Update" : "Add") {
                    showingApiKeyAlert = true
                }
                .foregroundColor(ColorPalette.primaryAction)
            }
            
            if openAIService.hasApiKey {
                Button("Test Connection") {
                    Task {
                        await testAPIConnection()
                    }
                }
                .foregroundColor(ColorPalette.primaryAction)
            }
        }
    }
    
    private var advancedSection: some View {
        Section("Advanced") {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Typography.body("Cache Status")
                    Typography.caption(sharedDataManager.debugInfo)
                }
                Spacer()
            }
            
            Button("Clear Cache") {
                showingClearCacheAlert = true
            }
            .foregroundColor(.red)
            
            Button("Refresh Widgets") {
                WidgetCenter.shared.reloadAllTimelines()
            }
            .foregroundColor(ColorPalette.primaryAction)
        }
    }
    
    private var aboutSection: some View {
        Section("About") {
            HStack {
                Typography.body("Version")
                Spacer()
                Typography.bodySecondary("1.0.0")
            }
            
            Link(destination: URL(string: "https://github.com/yourusername/petalpulse")!) {
                Typography.body("GitHub Repository")
            }
            
            Link(destination: URL(string: "mailto:support@petalpulse.app")!) {
                Typography.body("Support")
            }
        }
    }
    
    private func testAPIConnection() async {
        do {
            let _ = try await openAIService.generateAffirmations(
                count: 1,
                theme: .gratitude,
                isPoetic: false
            )
        } catch {
            print("API Test failed: \(error)")
        }
    }
}

struct ThemeSelectorView: View {
    @State private var userPreferences = UserPreferences.shared
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        List {
            ForEach(AffirmationTheme.allCases, id: \.self) { theme in
                Button {
                    userPreferences.selectedTheme = theme
                    dismiss()
                } label: {
                    HStack(spacing: 16) {
                        Image(systemName: theme.icon)
                            .foregroundColor(ColorPalette.themeColor(for: theme))
                            .frame(width: 24)
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Typography.body(theme.rawValue)
                                .foregroundColor(ColorPalette.text)
                            Typography.caption(theme.description)
                        }
                        
                        Spacer()
                        
                        if userPreferences.selectedTheme == theme {
                            Image(systemName: "checkmark")
                                .foregroundColor(ColorPalette.primaryAction)
                        }
                    }
                    .padding(.vertical, 4)
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
        .navigationTitle("Choose Theme")
        .navigationBarTitleDisplayMode(.large)
    }
}

struct ToneSettingsView: View {
    @State private var userPreferences = UserPreferences.shared
    @State private var toneSettings: ToneSettings
    
    init() {
        let preferences = UserPreferences.shared
        _toneSettings = State(initialValue: preferences.toneSettings)
    }
    
    var body: some View {
        List {
            Section {
                VStack(alignment: .leading, spacing: 16) {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Typography.body("Energy Level")
                            Spacer()
                            Typography.bodySecondary(toneSettings.energyDescription)
                        }
                        
                        HStack {
                            Typography.caption("Calm")
                            Slider(value: $toneSettings.energyLevel, in: -1...1)
                                .tint(ColorPalette.primaryAction)
                            Typography.caption("Energized")
                        }
                    }
                    
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Typography.body("Communication Style")
                            Spacer()
                            Typography.bodySecondary(toneSettings.boldnessDescription)
                        }
                        
                        HStack {
                            Typography.caption("Gentle")
                            Slider(value: $toneSettings.boldnessLevel, in: -1...1)
                                .tint(ColorPalette.primaryAction)
                            Typography.caption("Bold")
                        }
                    }
                }
                .padding(.vertical, 8)
            } header: {
                Text("Tone Preferences")
            } footer: {
                Text("These settings influence how your affirmations are written and delivered")
            }
            
            Section("Preview") {
                VStack(alignment: .leading, spacing: 12) {
                    Typography.bodySecondary("Sample affirmation with current settings:")
                    
                    GlassCard(padding: 16) {
                        Typography.affirmationText(getSampleAffirmation())
                    }
                }
            }
        }
        .navigationTitle("Tone Settings")
        .navigationBarTitleDisplayMode(.large)
        .onChange(of: toneSettings) { _, newValue in
            userPreferences.toneSettings = newValue
        }
    }
    
    private func getSampleAffirmation() -> String {
        let energyAdjective = toneSettings.energyLevel > 0.3 ? "vibrant" : toneSettings.energyLevel < -0.3 ? "peaceful" : "balanced"
        let styleAdjective = toneSettings.boldnessLevel > 0.3 ? "powerful" : toneSettings.boldnessLevel < -0.3 ? "gentle" : "steady"
        
        return "You are a \(energyAdjective) and \(styleAdjective) force for good in this world."
    }
}

struct MoodHistoryView: View {
    @State private var userPreferences = UserPreferences.shared
    
    var body: some View {
        List {
            if userPreferences.dailyMoodHistory.isEmpty {
                ContentUnavailableView(
                    "No Mood History",
                    systemImage: "face.smiling",
                    description: Text("Start tracking your daily mood to see patterns over time")
                )
            } else {
                ForEach(userPreferences.dailyMoodHistory.reversed()) { entry in
                    HStack {
                        Text(entry.emoji)
                            .font(.title2)
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Typography.body(entry.description)
                            Typography.caption(entry.date.formatted(date: .abbreviated, time: .omitted))
                        }
                        
                        Spacer()
                        
                        Rectangle()
                            .fill(ColorPalette.moodColor(for: entry.mood))
                            .frame(width: 4, height: 40)
                            .cornerRadius(2)
                    }
                    .padding(.vertical, 4)
                }
            }
        }
        .navigationTitle("Mood History")
        .navigationBarTitleDisplayMode(.large)
    }
}

#Preview {
    SettingsView()
}