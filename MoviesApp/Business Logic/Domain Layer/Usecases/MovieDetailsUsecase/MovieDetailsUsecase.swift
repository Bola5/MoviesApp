//
//  MovieDetailsUseCase.swift
//  MoviesApp
//
//  Created by Paula Fayez on 04/08/2025.
//

import Foundation
import Combine

protocol MovieDetailsUseCaseProtocol {
    func fetchMovieDetails(id: Int, forceRefresh: Bool) -> AnyPublisher<MovieDetails, Error>
}

final class MovieDetailsUseCase: MovieDetailsUseCaseProtocol {
    private let repository: MovieDetailsRepositoryProtocol
    
    init(repository: MovieDetailsRepositoryProtocol = MovieDetailsRepository()) {
        self.repository = repository
    }
    
    func fetchMovieDetails(id: Int, forceRefresh: Bool = false) -> AnyPublisher<MovieDetails, Error> {
        return repository.fetchMovieDetails(id: id, forceRefresh: forceRefresh)
    }
}