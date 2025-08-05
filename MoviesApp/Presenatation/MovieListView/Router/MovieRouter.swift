//
//  MovieRouter.swift
//  MoviesApp
//
//  Created by Paula Fayez on 04/08/2025.
//

import SwiftUI
import Combine

// MARK: - Router Protocol
protocol MovieRouterProtocol {
    func navigateToMovieDetails(movie: Movie) async
    func navigateBack() async
}

// MARK: - Router Implementation
class MovieRouter: ObservableObject, MovieRouterProtocol {
    @Published var path = NavigationPath()
    
    @MainActor
    func navigateToMovieDetails(movie: Movie) {
        path.append(movie)
    }
    
    @MainActor
    func navigateBack() {
        if !path.isEmpty {
            path.removeLast()
        }
    }
    
    @MainActor
    func clearNavigation() {
        path = NavigationPath()
    }
}

// MARK: - Environment Key
struct MovieRouterKey: EnvironmentKey {
    static let defaultValue = MovieRouter()
}
