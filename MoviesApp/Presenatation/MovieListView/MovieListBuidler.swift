//
//  MovieListBuidler.swift
//  MoviesApp
//
//  Created by Paula Fayez on 04/08/2025.
//

import SwiftUI

// MARK: - MovieListBuilder
struct MovieListBuilder {
    
    @MainActor
    static func build() -> some View {
        let networkManager = NetworkManager.shared
        let cachingManager = CachingManager.shared
        
        // Data Sources
        let remoteDataSource = MovieListRemoteDataSource(networkManager: networkManager)
        let localDataSource = MovieListLocalDataSource()
        
        // Repository
        let repository = MovieListRepository(
            remoteDataSource: remoteDataSource,
            localDataSource: localDataSource,
            cachingManager: cachingManager
        )
        
        // Use Case
        let useCase = MovieListUseCase(repository: repository)
        
        // View Model
        let viewModel = MovieListViewModel(useCase: useCase, cachingManager: cachingManager)
        
        return MovieListView(viewModel: viewModel)
    }
}

// MARK: - MovieListView with Navigation
struct MovieListViewWithNavigation: View {
    @StateObject private var router = MovieRouter()
    
    var body: some View {
        NavigationStack(path: $router.path) {
            MovieListBuilder.build()
                .environment(\.movieRouter, router)
                .navigationDestination(for: Movie.self) { movie in
                    MovieDetailsBuilder.build(movie: movie)
                        .environment(\.movieRouter, router)
                }
        }
    }
}

