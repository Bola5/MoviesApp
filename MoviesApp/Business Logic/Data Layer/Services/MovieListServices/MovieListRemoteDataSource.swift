//
//  MovieListRemoteDataSource.swift
//  MoviesApp
//
//  Created by Paula Fayez on 04/08/2025.
//

import Foundation
import Combine

protocol MovieListRemoteDataSourceProtocol {
    func fetchMovies(page: Int) -> AnyPublisher<MovieListResponse, Error>
    func fetchGenres() -> AnyPublisher<GenreListResponse, Error>
}

final class MovieListRemoteDataSource: MovieListRemoteDataSourceProtocol {
    private let networkManager: NetworkManagerProtocol
    
    init(networkManager: NetworkManagerProtocol = NetworkManager.shared) {
        self.networkManager = networkManager
    }
    
    func fetchMovies(page: Int) -> AnyPublisher<MovieListResponse, Error> {
        guard let url = EndPoints.trendingMovies(page: page).url else {
            return Fail<MovieListResponse, Error>(error: AppError.networkError("Invalid URL"))
                .eraseToAnyPublisher()
        }
                
        return networkManager.fetchData(from: url)
            .handleEvents(receiveOutput: { response in
                if let firstMovie = response.results.first {
                    print("MovieListRemoteDataSource: First movie - ID: \(firstMovie.id), Title: \(firstMovie.title)")
                }
            })
            .eraseToAnyPublisher()
    }
    
    func fetchGenres() -> AnyPublisher<GenreListResponse, Error> {
        guard let url = EndPoints.genres.url else {
            return Fail<GenreListResponse, Error>(error: AppError.networkError("Invalid URL"))
                .eraseToAnyPublisher()
        }
        
        return networkManager.fetchData(from: url)
            .eraseToAnyPublisher()
    }
}
