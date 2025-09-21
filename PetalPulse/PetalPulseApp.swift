//
//  PetalPulseApp.swift
//  PetalPulse
//
//  Created by George LIAO on 21/09/2025.
//

import SwiftUI

@main
struct PetalPulseApp: App {
    @State private var deepLinkHandler = DeepLinkHandler.shared
    private let backgroundTaskManager = BackgroundTaskManager.shared
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .onOpenURL { url in
                    deepLinkHandler.handleURL(url)
                }
                .onAppear {
                    configureAppearance()
                    setupBackgroundTasks()
                    backgroundTaskManager.handleAppLaunch()
                }
                .onReceive(NotificationCenter.default.publisher(for: UIApplication.didEnterBackgroundNotification)) { _ in
                    backgroundTaskManager.handleAppBackground()
                }
        }
    }
    
    private func configureAppearance() {
        let appearance = UINavigationBarAppearance()
        appearance.configureWithTransparentBackground()
        appearance.backgroundColor = UIColor.clear
        appearance.titleTextAttributes = [
            .foregroundColor: UIColor.label,
            .font: UIFont.systemFont(ofSize: 20, weight: .semibold)
        ]
        appearance.largeTitleTextAttributes = [
            .foregroundColor: UIColor.label,
            .font: UIFont.systemFont(ofSize: 34, weight: .bold)
        ]
        
        UINavigationBar.appearance().standardAppearance = appearance
        UINavigationBar.appearance().scrollEdgeAppearance = appearance
        UINavigationBar.appearance().compactAppearance = appearance
        
        UITabBar.appearance().backgroundColor = UIColor.systemBackground.withAlphaComponent(0.8)
        UITabBar.appearance().unselectedItemTintColor = UIColor.secondaryLabel
    }
    
    private func setupBackgroundTasks() {
        backgroundTaskManager.registerBackgroundTasks()
    }
}
