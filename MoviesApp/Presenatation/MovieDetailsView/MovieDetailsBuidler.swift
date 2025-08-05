//
//  MovieDetailsBuidler.swift
//  MoviesApp
//
//  Created by Paula Fayez on 04/08/2025.
//

import SwiftUI

// MARK: - MovieDetailsBuilder
struct MovieDetailsBuilder {
    
    @MainActor
    static func build(movie: Movie) -> some View {
        let networkManager = NetworkManager.shared
        let cachingManager = CachingManager.shared
        
        // Data Sources
        let remoteDataSource = MovieDetailsRemoteDataSource(networkManager: networkManager)
        let localDataSource = MovieDetailsLocalDataSource()
        
        // Repository
        let repository = MovieDetailsRepository(
            remoteDataSource: remoteDataSource,
            localDataSource: localDataSource,
            cachingManager: cachingManager
        )
        
        // Use Case
        let useCase = MovieDetailsUseCase(repository: repository)
        
        // View Model
        let viewModel = MovieDetailsViewModel(movie: movie, useCase: useCase)
        
        return MovieDetailsView(movie: movie, viewModel: viewModel)
    }
}
