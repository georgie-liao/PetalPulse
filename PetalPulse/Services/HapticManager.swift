import UIKit

class HapticManager {
    static let shared = HapticManager()
    
    private let lightImpact = UIImpactFeedbackGenerator(style: .light)
    private let mediumImpact = UIImpactFeedbackGenerator(style: .medium)
    private let heavyImpact = UIImpactFeedbackGenerator(style: .heavy)
    private let selectionFeedback = UISelectionFeedbackGenerator()
    private let notificationFeedback = UINotificationFeedbackGenerator()
    
    private init() {
        prepareGenerators()
    }
    
    private func prepareGenerators() {
        lightImpact.prepare()
        mediumImpact.prepare()
        heavyImpact.prepare()
        selectionFeedback.prepare()
        notificationFeedback.prepare()
    }
    
    // MARK: - Public Interface
    
    func petalRefresh() {
        mediumImpact.impactOccurred()
        
        // Add a subtle second tap for the "blooming" effect
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            self.lightImpact.impactOccurred()
        }
    }
    
    func buttonTap() {
        lightImpact.impactOccurred()
    }
    
    func selectionChanged() {
        selectionFeedback.selectionChanged()
    }
    
    func themeChanged() {
        mediumImpact.impactOccurred()
    }
    
    func moodSelected() {
        lightImpact.impactOccurred()
    }
    
    func settingToggled() {
        selectionFeedback.selectionChanged()
    }
    
    func affirmationGenerated() {
        notificationFeedback.notificationOccurred(.success)
    }
    
    func error() {
        notificationFeedback.notificationOccurred(.error)
    }
    
    func warning() {
        notificationFeedback.notificationOccurred(.warning)
    }
    
    func poeticModeActivated() {
        // Special sequence for poetic mode
        heavyImpact.impactOccurred()
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
            self.lightImpact.impactOccurred()
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            self.lightImpact.impactOccurred()
        }
    }
    
    func cardFlip() {
        // Subtle feedback for card flip animation
        lightImpact.impactOccurred()
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            self.lightImpact.impactOccurred()
        }
    }
    
    func pullToRefreshStart() {
        lightImpact.impactOccurred()
    }
    
    func pullToRefreshTriggered() {
        mediumImpact.impactOccurred()
    }
    
    // MARK: - Batch Operations
    
    func successPattern() {
        lightImpact.impactOccurred()
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            self.mediumImpact.impactOccurred()
        }
    }
    
    func celebrationPattern() {
        for i in 0..<3 {
            DispatchQueue.main.asyncAfter(deadline: .now() + Double(i) * 0.15) {
                self.lightImpact.impactOccurred()
            }
        }
    }
    
    // MARK: - Accessibility
    
    var isHapticsEnabled: Bool {
        // Check if haptics are enabled in accessibility settings
        return !UIAccessibility.isReduceMotionEnabled
    }
    
    private func executeIfEnabled(_ hapticAction: () -> Void) {
        guard isHapticsEnabled else { return }
        hapticAction()
    }
}