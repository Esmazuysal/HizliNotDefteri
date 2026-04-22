//
//  HizliNotDefteriApp.swift
//  HizliNotDefteri
//
//  Created by Esma Zeynep Uysal on 22.04.2026.
//

import SwiftUI
import SwiftData

@main
struct HizliNotDefteriApp: App {
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            Item.self,
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(sharedModelContainer)
    }
}
