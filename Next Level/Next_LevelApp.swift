//
//  Next_LevelApp.swift
//  Next Level
//
//  Created by Sid Moparthi on 10/16/25.
//

import SwiftUI
import SwiftData

@main
struct Next_LevelApp: App {
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            ChocolateSection.self,
            ChocolateItem.self,
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()
    
    init() {
        // Sync seed data on app launch
        let context = sharedModelContainer.mainContext
        try? SeedDataLoader.loadSeed(into: context)
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .preferredColorScheme(.light)
        }
        .modelContainer(sharedModelContainer)
    }
}
