//
//  MoviesAppApp.swift
//  MoviesApp
//
//  Created by Paula Fayez on 04/08/2025.
//

import SwiftUI

@main
struct MoviesAppApp: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
