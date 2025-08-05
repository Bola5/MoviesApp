//
//  MovieListUseCase.swift
//  MoviesApp
//
//  Created by Paula Fayez on 04/08/2025.
//

import Foundation
import Combine

protocol MovieListUseCaseProtocol {
    func fetchMovies(page: Int, forceRefresh: Bool) -> AnyPublisher<MovieListResponse, Error>
    func fetchGenres(forceRefresh: Bool) -> AnyPublisher<GenreListResponse, Error>
    func filterMovies(_ movies: [Movie], by searchText: String, selectedGenres: Set<Genre>) -> [Movie]
}

final class MovieListUseCase: MovieListUseCaseProtocol {
    private let repository: MovieListRepositoryProtocol
    
    init(repository: MovieListRepositoryProtocol = MovieListRepository()) {
        self.repository = repository
    }
    
    func fetchMovies(page: Int, forceRefresh: Bool = false) -> AnyPublisher<MovieListResponse, Error> {
        return repository.fetchMovies(page: page, forceRefresh: forceRefresh)
    }
    
    func fetchGenres(forceRefresh: Bool = false) -> AnyPublisher<GenreListResponse, Error> {
        return repository.fetchGenres(forceRefresh: forceRefresh)
    }
    
    func filterMovies(_ movies: [Movie], by searchText: String, selectedGenres: Set<Genre>) -> [Movie] {
        var filteredMovies = movies
        
        // Apply search filter
        if !searchText.isEmpty {
            filteredMovies = filteredMovies.filter { movie in
                movie.title.localizedCaseInsensitiveContains(searchText) ||
                (movie.overview?.localizedCaseInsensitiveContains(searchText) ?? false)
            }
        }
        
        // Apply genre filter
        if !selectedGenres.isEmpty {
            let selectedGenreIDs = Set(selectedGenres.map { $0.id })
            filteredMovies = filteredMovies.filter { movie in
                guard let genreIDs = movie.genreIDs else { return false }
                return !Set(genreIDs).isDisjoint(with: selectedGenreIDs)
            }
        }
        
        return filteredMovies
    }
}