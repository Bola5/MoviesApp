//
//  MovieListUseCaseTests.swift
//  MoviesAppTests
//
//  Created by Paula Fayez on 04/08/2025.
//

import XCTest
import Combine
@testable import MoviesApp

final class MovieListUseCaseTests: XCTestCase {
    private var useCase: MovieListUseCase!
    private var mockRepository: MockMovieListRepository!
    private var cancellables: Set<AnyCancellable>!
    
    override func setUp() {
        super.setUp()
        mockRepository = MockMovieListRepository()
        useCase = MovieListUseCase(repository: mockRepository)
        cancellables = Set<AnyCancellable>()
    }
    
    override func tearDown() {
        cancellables = nil
        useCase = nil
        mockRepository = nil
        super.tearDown()
    }
    
    func testFetchMoviesSuccess() {
        // Given
        let expectation = XCTestExpectation(description: "Fetch movies completes")
        let expectedMovies = createMockMovies()
        let expectedResponse = MovieListResponse(page: 1, results: expectedMovies, totalPages: 10, totalResults: 200)
        mockRepository.moviesResult = .success(expectedResponse)
        
        // When
        useCase.fetchMovies(page: 1)
            .sink(
                receiveCompletion: { completion in
                    if case .failure = completion {
                        XCTFail("Expected success")
                    }
                    expectation.fulfill()
                },
                receiveValue: { response in
                    // Then
                    XCTAssertEqual(response.page, 1)
                    XCTAssertEqual(response.results.count, expectedMovies.count)
                    XCTAssertEqual(response.totalPages, 10)
                }
            )
            .store(in: &cancellables)
        
        wait(for: [expectation], timeout: 5.0)
    }
    
    func testFilterMoviesByTitle() {
        // Given
        let movies = createMockMovies()
        let searchText = "Action"
        
        // When
        let filteredMovies = useCase.filterMovies(movies, by: searchText, selectedGenres: Set<Genre>())
        
        // Then
        XCTAssertTrue(filteredMovies.allSatisfy { $0.title.localizedCaseInsensitiveContains(searchText) || ($0.overview?.localizedCaseInsensitiveContains(searchText) ?? false) })
    }
    
    func testFilterMoviesByGenre() {
        // Given
        let movies = createMockMovies()
        let actionGenre = Genre(id: 28, name: "Action")
        let selectedGenres = Set([actionGenre])
        
        // When
        let filteredMovies = useCase.filterMovies(movies, by: "", selectedGenres: selectedGenres)
        
        // Then
        XCTAssertTrue(filteredMovies.allSatisfy { movie in
            guard let genreIDs = movie.genreIDs else { return false }
            return genreIDs.contains(28)
        })
    }
    
    private func createMockMovies() -> [Movie] {
        return [
            Movie(
                id: 1,
                title: "Action Movie",
                posterPath: "/poster1.jpg",
                releaseDate: "2023-01-01",
                overview: "An exciting action movie",
                genreIDs: [28, 12],
                voteAverage: 8.0,
                voteCount: 1000,
                popularity: 100.0,
                adult: false,
                backdropPath: "/backdrop1.jpg",
                originalLanguage: "en",
                originalTitle: "Action Movie",
                video: false
            ),
            Movie(
                id: 2,
                title: "Comedy Movie",
                posterPath: "/poster2.jpg",
                releaseDate: "2023-02-01",
                overview: "A funny comedy movie",
                genreIDs: [35],
                voteAverage: 7.5,
                voteCount: 800,
                popularity: 80.0,
                adult: false,
                backdropPath: "/backdrop2.jpg",
                originalLanguage: "en",
                originalTitle: "Comedy Movie",
                video: false
            )
        ]
    }
}

// MARK: - Mock Repository
class MockMovieListRepository: MovieListRepositoryProtocol {
    var moviesResult: Result<MovieListResponse, Error> = .success(MovieListResponse(page: 1, results: [], totalPages: 1, totalResults: 0))
    var genresResult: Result<GenreListResponse, Error> = .success(GenreListResponse(genres: []))
    
    func fetchMovies(page: Int, forceRefresh: Bool) -> AnyPublisher<MovieListResponse, Error> {
        return moviesResult.publisher.eraseToAnyPublisher()
    }
    
    func fetchGenres(forceRefresh: Bool) -> AnyPublisher<GenreListResponse, Error> {
        return genresResult.publisher.eraseToAnyPublisher()
    }
}