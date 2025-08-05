//
//  MovieListViewModel.swift
//  MoviesApp
//
//  Created by Paula Fayez on 04/08/2025.
//

import Foundation
import Combine
import SwiftUI

@MainActor
final class MovieListViewModel: ObservableObject {
    // MARK: - Published Properties
    @Published var movies: [Movie] = []
    @Published var genres: [Genre] = []
    @Published var selectedGenreIDs: Set<Int> = []
    @Published var searchText: String = ""
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    @Published var hasMorePages: Bool = true
    
    // MARK: - Private Properties
    private let useCase: MovieListUseCaseProtocol
    private let cachingManager: CachingManagerProtocol
    private var cancellables = Set<AnyCancellable>()
    private var movieLoadingCancellable: AnyCancellable?
    private var currentPage = 1
    private var allMovies: [Movie] = []
    
    // MARK: - Initialization
    init(
        useCase: MovieListUseCaseProtocol = MovieListUseCase(),
        cachingManager: CachingManagerProtocol = CachingManager.shared
    ) {
        self.useCase = useCase
        self.cachingManager = cachingManager
        setupSearchPublisher()
    }
    
    // MARK: - Public Methods
    func loadInitialData() {
        loadMovies()
        loadGenres()
    }
    
    func loadMoreMovies() {
        guard hasMorePages && !isLoading else { return }
        currentPage += 1
        loadMovies()
    }
    
    func refreshData() {
        resetData()
        loadMovies(forceRefresh: true)
        loadGenres(forceRefresh: true)
    }
    
    func toggleGenre(_ genre: Genre) {
        if selectedGenreIDs.contains(genre.id) {
            selectedGenreIDs.remove(genre.id)
        } else {
            selectedGenreIDs.insert(genre.id)
        }
                
        applyFilters()
    }
    
    // MARK: - Private Methods
    
    private func setupSearchPublisher() {
        $searchText
            .debounce(for: .milliseconds(500), scheduler: DispatchQueue.main)
            .removeDuplicates()
            .sink { [weak self] _ in
                self?.applyFilters()
            }
            .store(in: &cancellables)
    }
    
    private func loadMovies(forceRefresh: Bool = false) {
        guard !isLoading else { return }
        
        isLoading = true
        errorMessage = nil
        
        movieLoadingCancellable = useCase.fetchMovies(page: currentPage, forceRefresh: forceRefresh)
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { [weak self] completion in
                    self?.isLoading = false
                    
                    if case .failure(let error) = completion {
                        self?.errorMessage = error.localizedDescription
                    }
                },
                receiveValue: { [weak self] response in
                    guard let self = self else { return }
                                        
                    if self.currentPage == 1 {
                        self.allMovies = response.results
                    } else {
                        self.allMovies.append(contentsOf: response.results)
                    }
                    
                    self.hasMorePages = self.currentPage < (response.totalPages ?? 0)
                    self.applyFilters()
                }
            )
    }
    
    private func loadGenres(forceRefresh: Bool = false) {
        useCase.fetchGenres(forceRefresh: forceRefresh)
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { [weak self] completion in
                    if case .failure(let error) = completion {
                        self?.errorMessage = error.localizedDescription
                    }
                },
                receiveValue: { [weak self] response in
                    self?.genres = response.genres
                }
            )
            .store(in: &cancellables)
    }
    
    private func resetPagination() {
        movieLoadingCancellable?.cancel()
        currentPage = 1
        allMovies.removeAll()
        movies.removeAll()
        hasMorePages = true
        isLoading = false
    }
    
    private func applyFilters() {
        var filtered = allMovies
        
        // Apply genre filtering
        if !selectedGenreIDs.isEmpty {
            filtered = filtered.filter { movie in
                guard let genreIDs = movie.genreIDs, !genreIDs.isEmpty else { 
                    return false
                }
                let hasMatchingGenre = !selectedGenreIDs.isDisjoint(with: genreIDs)
                return hasMatchingGenre
            }
        }
        
        // Apply search filtering
        if !searchText.isEmpty {
            filtered = filtered.filter {
                $0.title.localizedCaseInsensitiveContains(searchText) ||
                ($0.overview?.localizedCaseInsensitiveContains(searchText) ?? false)
            }
        }
        
        // Update the movies array
        movies = filtered
    }
    
    // MARK: - Cache Management
    
    func clearAllCache() {
        cachingManager.clearAllCache()
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { completion in
                    if case .failure(let error) = completion {
                        self.errorMessage = "Failed to clear cache: \(error.localizedDescription)"
                    }
                },
                receiveValue: { _ in
                    self.resetData()
                    self.loadInitialData()
                }
            )
            .store(in: &cancellables)
    }
    
    func getCacheInfo() -> AnyPublisher<String, Error> {
        return cachingManager.getCacheSize()
    }
    
    // MARK: - Reset Data
    private func resetData() {
        movieLoadingCancellable?.cancel()
        currentPage = 1
        allMovies.removeAll()
        movies.removeAll()
        hasMorePages = true
        isLoading = false
        errorMessage = nil
        selectedGenreIDs.removeAll()
        searchText = ""
    }
}
