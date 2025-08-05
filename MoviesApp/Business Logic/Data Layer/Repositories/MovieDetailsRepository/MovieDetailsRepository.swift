//
//  MovieDetailsRepository.swift
//  MoviesApp
//
//  Created by Paula Fayez on 04/08/2025.
//

import Foundation
import Combine

protocol MovieDetailsRepositoryProtocol {
    func fetchMovieDetails(id: Int, forceRefresh: Bool) -> AnyPublisher<MovieDetails, Error>
}

final class MovieDetailsRepository: MovieDetailsRepositoryProtocol {
    private let remoteDataSource: MovieDetailsRemoteDataSourceProtocol
    private let localDataSource: MovieDetailsLocalDataSourceProtocol
    private let cachingManager: CachingManagerProtocol
    private var cancellables = Set<AnyCancellable>()
    
    init(
        remoteDataSource: MovieDetailsRemoteDataSourceProtocol = MovieDetailsRemoteDataSource(),
        localDataSource: MovieDetailsLocalDataSourceProtocol = MovieDetailsLocalDataSource(),
        cachingManager: CachingManagerProtocol = CachingManager.shared
    ) {
        self.remoteDataSource = remoteDataSource
        self.localDataSource = localDataSource
        self.cachingManager = cachingManager
    }
    
    func fetchMovieDetails(id: Int, forceRefresh: Bool = false) -> AnyPublisher<MovieDetails, Error> {
        if forceRefresh {
            return fetchDetailsFromRemote(id: id)
        } else {
            // Try cache first, fallback to remote
            return cachingManager.fetchCachedMovieDetails(id: id)
                .flatMap { [weak self] cachedDetails -> AnyPublisher<MovieDetails, Error> in
                    guard let self = self else {
                        return Fail(error: AppError.dataError("Repository deallocated"))
                            .eraseToAnyPublisher()
                    }
                    
                    if let details = cachedDetails {
                        return Just(details)
                            .setFailureType(to: Error.self)
                            .eraseToAnyPublisher()
                    } else {
                        return self.fetchDetailsFromRemote(id: id)
                    }
                }
                .catch { [weak self] _ -> AnyPublisher<MovieDetails, Error> in
                    guard let self = self else {
                        return Fail(error: AppError.dataError("Repository deallocated"))
                            .eraseToAnyPublisher()
                    }
                    return self.fetchDetailsFromRemote(id: id)
                }
                .eraseToAnyPublisher()
        }
    }
    
    // MARK: - Private Methods
    
    private func fetchDetailsFromRemote(id: Int) -> AnyPublisher<MovieDetails, Error> {
        return remoteDataSource.fetchMovieDetails(id: id)
            .handleEvents(receiveOutput: { [weak self] details in
                guard let self = self else { return }
                // Cache the response using CachingManager
                self.cachingManager.saveMovieDetails(details)
                    .sink(
                        receiveCompletion: { _ in },
                        receiveValue: { _ in }
                    )
                    .store(in: &self.cancellables)
            })
            .eraseToAnyPublisher()
    }
}