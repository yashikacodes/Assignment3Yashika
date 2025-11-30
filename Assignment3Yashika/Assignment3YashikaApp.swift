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
    
    @StateObject var fetch = GetData()

    var body: some Scene {
        WindowGroup {
            ContentView(fetch:fetch)
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
