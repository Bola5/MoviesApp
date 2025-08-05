//
//  MovieListRepository.swift
//  MoviesApp
//
//  Created by Paula Fayez on 04/08/2025.
//

import Foundation
import Combine

protocol MovieListRepositoryProtocol {
    func fetchMovies(page: Int, forceRefresh: Bool) -> AnyPublisher<MovieListResponse, Error>
    func fetchGenres(forceRefresh: Bool) -> AnyPublisher<GenreListResponse, Error>
}

final class MovieListRepository: MovieListRepositoryProtocol {
    private let remoteDataSource: MovieListRemoteDataSourceProtocol
    private let localDataSource: MovieListLocalDataSourceProtocol
    private let cachingManager: CachingManagerProtocol
    private var cancellables = Set<AnyCancellable>()
    
    init(
        remoteDataSource: MovieListRemoteDataSourceProtocol = MovieListRemoteDataSource(),
        localDataSource: MovieListLocalDataSourceProtocol = MovieListLocalDataSource(),
        cachingManager: CachingManagerProtocol = CachingManager.shared
    ) {
        self.remoteDataSource = remoteDataSource
        self.localDataSource = localDataSource
        self.cachingManager = cachingManager
    }
    
    func fetchMovies(page: Int, forceRefresh: Bool = false) -> AnyPublisher<MovieListResponse, Error> {
        
        if forceRefresh || page > 1 {
            return fetchMoviesFromRemote(page: page)
        } else {
            return cachingManager.fetchCachedMovies()
                .flatMap { [weak self] cachedMovies -> AnyPublisher<MovieListResponse, Error> in
                    guard let self = self else {
                        return Fail(error: AppError.dataError("Repository deallocated"))
                            .eraseToAnyPublisher()
                    }
                                        
                    if cachedMovies.isEmpty {
                        return self.fetchMoviesFromRemote(page: page)
                    } else {
                        let response = MovieListResponse(
                            page: 1,
                            results: cachedMovies,
                            totalPages: 10,
                            totalResults: cachedMovies.count * 10
                        )
                        return Just(response)
                            .setFailureType(to: Error.self)
                            .eraseToAnyPublisher()
                    }
                }
                .catch { [weak self] error -> AnyPublisher<MovieListResponse, Error> in
                    guard let self = self else {
                        return Fail(error: AppError.dataError("Repository deallocated"))
                            .eraseToAnyPublisher()
                    }
                    return self.fetchMoviesFromRemote(page: page)
                }
                .eraseToAnyPublisher()
        }
    }
    
    func fetchGenres(forceRefresh: Bool = false) -> AnyPublisher<GenreListResponse, Error> {
        if forceRefresh {
            return fetchGenresFromRemote()
        } else {
            // Try local first, fallback to remote
            return cachingManager.fetchCachedGenres()
                .flatMap { [weak self] cachedGenres -> AnyPublisher<GenreListResponse, Error> in
                    guard let self = self else {
                        return Fail(error: AppError.dataError("Repository deallocated"))
                            .eraseToAnyPublisher()
                    }
                    
                    if cachedGenres.isEmpty {
                        return self.fetchGenresFromRemote()
                    } else {
                        let response = GenreListResponse(genres: cachedGenres)
                        return Just(response)
                            .setFailureType(to: Error.self)
                            .eraseToAnyPublisher()
                    }
                }
                .catch { [weak self] _ -> AnyPublisher<GenreListResponse, Error> in
                    guard let self = self else {
                        return Fail(error: AppError.dataError("Repository deallocated"))
                            .eraseToAnyPublisher()
                    }
                    return self.fetchGenresFromRemote()
                }
                .eraseToAnyPublisher()
        }
    }
    
    // MARK: - Private Methods
    
    private func fetchMoviesFromRemote(page: Int) -> AnyPublisher<MovieListResponse, Error> {
        return remoteDataSource.fetchMovies(page: page)
            .handleEvents(receiveOutput: { [weak self] response in
                guard let self = self else { return }
                self.cachingManager.saveMovies(response.results, for: page)
                    .sink(
                        receiveCompletion: { completion in
                            switch completion {
                            case .finished:
                                print("MovieListRepository: Successfully cached movies")
                            case .failure(let error):
                                print("MovieListRepository: Failed to cache movies: \(error)")
                            }
                        },
                        receiveValue: { _ in }
                    )
                    .store(in: &self.cancellables)
            })
            .eraseToAnyPublisher()
    }
    
    private func fetchGenresFromRemote() -> AnyPublisher<GenreListResponse, Error> {
        return remoteDataSource.fetchGenres()
            .handleEvents(receiveOutput: { [weak self] response in
                guard let self = self else { return }
                // Cache the response using CachingManager
                self.cachingManager.saveGenres(response.genres)
                    .sink(
                        receiveCompletion: { _ in },
                        receiveValue: { _ in }
                    )
                    .store(in: &self.cancellables)
            })
            .eraseToAnyPublisher()
    }
}
