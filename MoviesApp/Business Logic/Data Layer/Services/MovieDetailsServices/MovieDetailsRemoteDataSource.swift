//
//  MovieDetailsRemoteDataSource.swift
//  MoviesApp
//
//  Created by Paula Fayez on 04/08/2025.
//

import Foundation
import Combine

protocol MovieDetailsRemoteDataSourceProtocol {
    func fetchMovieDetails(id: Int) -> AnyPublisher<MovieDetails, Error>
}

final class MovieDetailsRemoteDataSource: MovieDetailsRemoteDataSourceProtocol {
    private let networkManager: NetworkManagerProtocol
    
    init(networkManager: NetworkManagerProtocol = NetworkManager.shared) {
        self.networkManager = networkManager
    }
    
    func fetchMovieDetails(id: Int) -> AnyPublisher<MovieDetails, Error> {
        guard let url = EndPoints.movieDetails(id: id).url else {
            return Fail<MovieDetails, Error>(error: AppError.networkError("Invalid URL"))
                .eraseToAnyPublisher()
        }
        
        return networkManager.fetchData(from: url)
            .eraseToAnyPublisher()
    }
}