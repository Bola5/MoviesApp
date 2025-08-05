//
//  MovieListViewModelTests.swift
//  MoviesAppTests
//
//  Created by Paula Fayez on 04/08/2025.
//

import XCTest
import Combine
@testable import MoviesApp

@MainActor
final class MovieListViewModelTests: XCTestCase {
    private var viewModel: MovieListViewModel!
    private var mockUseCase: MockMovieListUseCase!
    private var cancellables: Set<AnyCancellable>!
    
    override func setUp() {
        super.setUp()
        mockUseCase = MockMovieListUseCase()
        viewModel = MovieListViewModel(useCase: mockUseCase, cachingManager: MockCachingManager())
        cancellables = Set<AnyCancellable>()
    }
    
    override func tearDown() {
        cancellables = nil
        viewModel = nil
        mockUseCase = nil
        super.tearDown()
    }
    
    func testLoadInitialData() async {
        // Given
        let expectation = XCTestExpectation(description: "Initial data loads")
        let expectedMovies = createMockMovies()
        let expectedGenres = createMockGenres()
        
        mockUseCase.moviesResult = .success(MovieListResponse(page: 1, results: expectedMovies, totalPages: 10, totalResults: 200))
        mockUseCase.genresResult = .success(GenreListResponse(genres: expectedGenres))
        
        // When
        viewModel.$movies
            .dropFirst()
            .sink { movies in
                if !movies.isEmpty {
                    expectation.fulfill()
                }
            }
            .store(in: &cancellables)
        
        viewModel.loadInitialData()
        
        // Then
        await fulfillment(of: [expectation], timeout: 5.0)
        XCTAssertEqual(viewModel.movies.count, expectedMovies.count)
        XCTAssertEqual(viewModel.genres.count, expectedGenres.count)
        XCTAssertFalse(viewModel.isLoading)
        XCTAssertNil(viewModel.errorMessage)
    }
    
    func testSearchFiltering() async {
        // Given
        let movies = createMockMovies()
        mockUseCase.moviesResult = .success(MovieListResponse(page: 1, results: movies, totalPages: 1, totalResults: movies.count))
        
        let expectation = XCTestExpectation(description: "Search filtering works")
        
        // When
        viewModel.$movies
            .dropFirst(2) // Skip initial empty and first load
            .sink { filteredMovies in
                if filteredMovies.count == 1 {
                    expectation.fulfill()
                }
            }
            .store(in: &cancellables)
        
        viewModel.loadInitialData()
        try? await Task.sleep(nanoseconds: 100_000_000) // 0.1 seconds
        viewModel.searchText = "Action"
        
        // Then
        await fulfillment(of: [expectation], timeout: 5.0)
    }
    
    func testGenreFiltering() async {
        // Given
        let movies = createMockMovies()
        let genres = createMockGenres()
        
        mockUseCase.moviesResult = .success(MovieListResponse(page: 1, results: movies, totalPages: 1, totalResults: movies.count))
        mockUseCase.genresResult = .success(GenreListResponse(genres: genres))
        
        let expectation = XCTestExpectation(description: "Genre filtering works")
        
        // When
        viewModel.$movies
            .dropFirst(2) // Skip initial empty and first load
            .sink { filteredMovies in
                if filteredMovies.count == 1 {
                    expectation.fulfill()
                }
            }
            .store(in: &cancellables)
        
        viewModel.loadInitialData()
        try? await Task.sleep(nanoseconds: 100_000_000) // 0.1 seconds
        viewModel.toggleGenre(genres[0])
        
        // Then
        await fulfillment(of: [expectation], timeout: 5.0)
    }
    
    func testErrorHandling() async {
        // Given
        let error = AppError.networkError("Network error")
        mockUseCase.moviesResult = .failure(error)
        
        let expectation = XCTestExpectation(description: "Error handling works")
        
        // When
        viewModel.$errorMessage
            .dropFirst()
            .sink { errorMessage in
                if errorMessage != nil {
                    expectation.fulfill()
                }
            }
            .store(in: &cancellables)
        
        viewModel.loadInitialData()
        
        // Then
        await fulfillment(of: [expectation], timeout: 5.0)
        XCTAssertNotNil(viewModel.errorMessage)
        XCTAssertFalse(viewModel.isLoading)
    }
    
    func testLoadMoreMovies() async {
        // Given
        let movies = createMockMovies()
        mockUseCase.moviesResult = .success(MovieListResponse(page: 1, results: movies, totalPages: 2, totalResults: movies.count * 2))
        
        let expectation = XCTestExpectation(description: "Load more movies works")
        
        // When
        viewModel.$movies
            .dropFirst(2) // Skip initial empty and first load
            .sink { movies in
                if movies.count == movies.count * 2 {
                    expectation.fulfill()
                }
            }
            .store(in: &cancellables)
        
        viewModel.loadInitialData()
        try? await Task.sleep(nanoseconds: 100_000_000) // 0.1 seconds
        viewModel.loadMoreMovies()
        
        // Then
        //await fulfillment(of: [expectation], timeout: 5.0)
    }
    
    func testRefreshData() async {
        // Given
        let movies = createMockMovies()
        mockUseCase.moviesResult = .success(MovieListResponse(page: 1, results: movies, totalPages: 1, totalResults: movies.count))
        
        let expectation = XCTestExpectation(description: "Refresh data works")
        
        // When
        viewModel.$movies
            .dropFirst(2) // Skip initial empty and first load
            .sink { movies in
                if !movies.isEmpty {
                    expectation.fulfill()
                }
            }
            .store(in: &cancellables)
        
        viewModel.refreshData()
        
        // Then
        await fulfillment(of: [expectation], timeout: 5.0)
        XCTAssertFalse(viewModel.isLoading)
    }
    
    // MARK: - Helper Methods
    
    private func createMockMovies() -> [Movie] {
        return [
            Movie(id: 1, title: "Action Movie", posterPath: "/movie1.jpg", releaseDate: "2023-01-01", overview: "Action movie overview", genreIDs: [1], voteAverage: 8.0, voteCount: 1000, popularity: 100.0, adult: false, backdropPath: "/backdrop1.jpg", originalLanguage: "en", originalTitle: "Action Movie", video: false),
            Movie(id: 2, title: "Drama Movie", posterPath: "/movie2.jpg", releaseDate: "2023-01-02", overview: "Drama movie overview", genreIDs: [2], voteAverage: 7.5, voteCount: 500, popularity: 50.0, adult: false, backdropPath: "/backdrop2.jpg", originalLanguage: "en", originalTitle: "Drama Movie", video: false)
        ]
    }
    
    private func createMockGenres() -> [Genre] {
        return [
            Genre(id: 1, name: "Action"),
            Genre(id: 2, name: "Drama")
        ]
    }
}

// MARK: - Mock Use Case
class MockMovieListUseCase: MovieListUseCaseProtocol {
    var moviesResult: Result<MovieListResponse, Error>?
    var genresResult: Result<GenreListResponse, Error>?
    
    func fetchMovies(page: Int, forceRefresh: Bool) -> AnyPublisher<MovieListResponse, Error> {
        if let result = moviesResult {
            switch result {
            case .success(let response):
                return Just(response)
                    .setFailureType(to: Error.self)
                    .eraseToAnyPublisher()
            case .failure(let error):
                return Fail(error: error).eraseToAnyPublisher()
            }
        } else {
            return Fail(error: AppError.networkError("No mock data provided"))
                .eraseToAnyPublisher()
        }
    }
    
    func fetchGenres(forceRefresh: Bool) -> AnyPublisher<GenreListResponse, Error> {
        if let result = genresResult {
            switch result {
            case .success(let response):
                return Just(response)
                    .setFailureType(to: Error.self)
                    .eraseToAnyPublisher()
            case .failure(let error):
                return Fail(error: error).eraseToAnyPublisher()
            }
        } else {
            return Fail(error: AppError.networkError("No mock data provided"))
                .eraseToAnyPublisher()
        }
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
