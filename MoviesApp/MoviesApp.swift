//
//  MoviesApp.swift
//  MoviesApp
//
//  Created by Paula Fayez on 04/08/2025.
//

import SwiftUI

@main
struct MoviesApp: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            MovieListViewWithNavigation()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
