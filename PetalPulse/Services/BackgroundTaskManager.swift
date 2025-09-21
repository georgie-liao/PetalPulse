import Foundation
import BackgroundTasks
import WidgetKit

class BackgroundTaskManager {
    static let shared = BackgroundTaskManager()
    static let backgroundTaskIdentifier = "com.georgeliao.petalpulse.refresh"
    
    private init() {}
    
    func registerBackgroundTasks() {
        BGTaskScheduler.shared.register(
            forTaskWithIdentifier: Self.backgroundTaskIdentifier,
            using: nil
        ) { task in
            self.handleBackgroundRefresh(task: task as! BGAppRefreshTask)
        }
    }
    
    func scheduleBackgroundRefresh() {
        let request = BGAppRefreshTaskRequest(identifier: Self.backgroundTaskIdentifier)
        request.earliestBeginDate = Date(timeIntervalSinceNow: 6 * 60 * 60) // 6 hours
        
        do {
            try BGTaskScheduler.shared.submit(request)
        } catch {
            print("Could not schedule app refresh: \(error)")
        }
    }
    
    private func handleBackgroundRefresh(task: BGAppRefreshTask) {
        scheduleBackgroundRefresh()
        
        let operation = BackgroundRefreshOperation()
        
        task.expirationHandler = {
            operation.cancel()
        }
        
        operation.completionBlock = {
            task.setTaskCompleted(success: !operation.isCancelled)
        }
        
        let queue = OperationQueue()
        queue.addOperation(operation)
    }
}

class BackgroundRefreshOperation: Operation, @unchecked Sendable {
    override func main() {
        guard !isCancelled else { return }
        
        let sharedDataManager = SharedDataManager.shared
        let userPreferences = UserPreferences.shared
        let openAIService = OpenAIService.shared
        
        guard openAIService.hasApiKey,
              sharedDataManager.shouldRefreshCache || sharedDataManager.needsNewBatch else {
            return
        }
        
        let semaphore = DispatchSemaphore(value: 0)
        
        Task {
            do {
                let affirmations = try await openAIService.generateAffirmations(
                    count: 30,
                    theme: userPreferences.selectedTheme,
                    toneSettings: userPreferences.toneSettings,
                    userName: userPreferences.userName.isEmpty ? nil : userPreferences.userName,
                    mood: userPreferences.shouldShowMoodCheckIn() ? nil : userPreferences.currentMood,
                    timeOfDay: .current,
                    isPoetic: false
                )
                
                DispatchQueue.main.async {
                    sharedDataManager.saveAffirmations(affirmations)
                    semaphore.signal()
                }
                
            } catch {
                print("Background refresh failed: \(error)")
                semaphore.signal()
            }
        }
        
        semaphore.wait()
        
        WidgetCenter.shared.reloadAllTimelines()
    }
}

extension BackgroundTaskManager {
    func handleAppLaunch() {
        let sharedDataManager = SharedDataManager.shared
        
        sharedDataManager.rotateToNewAffirmation()
        
        if sharedDataManager.shouldRefreshCache {
            Task {
                await sharedDataManager.generateAndCacheAffirmations()
            }
        }
        
        scheduleBackgroundRefresh()
    }
    
    func handleAppBackground() {
        scheduleBackgroundRefresh()
    }
}