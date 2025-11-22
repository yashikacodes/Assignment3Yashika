//
//  Assignment3YashikaApp.swift
//  Assignment3Yashika
//
//  Created by Default User on 11/22/25.
//

import SwiftUI

@main
struct Assignment3YashikaApp: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
