//
//  RepositoryTests.swift
//  MoviesAppTests
//
//  Created by Paula Fayez on 04/08/2025.
//

import XCTest
import Combine
@testable import MoviesApp

final class RepositoryTests: XCTestCase {
    private var cancellables: Set<AnyCancellable>!
    
    override func setUp() {
        super.setUp()
        cancellables = Set<AnyCancellable>()
    }
    
    override func tearDown() {
        cancellables = nil
        super.tearDown()
    }
    
    // MARK: - MovieListRepository Tests
    
    func testMovieListRepositoryInitialization() {
        // Given
        let mockRemoteDataSource = MockMovieListRemoteDataSource()
        let mockLocalDataSource = MockMovieListLocalDataSource()
        let mockCachingManager = MockCachingManager()
        
        // When
        let repository = MovieListRepository(
            remoteDataSource: mockRemoteDataSource,
            localDataSource: mockLocalDataSource,
            cachingManager: mockCachingManager
        )
        
        // Then
        XCTAssertNotNil(repository)
    }
    
    func testMovieListRepositoryFetchMoviesSuccess() {
        // Given
        let mockRemoteDataSource = MockMovieListRemoteDataSource()
        let mockLocalDataSource = MockMovieListLocalDataSource()
        let mockCachingManager = MockCachingManager()
        
        let expectedMovies = [
            Movie(id: 1, title: "Movie 1", posterPath: "/movie1.jpg", releaseDate: "2023-01-01", overview: "Overview 1", genreIDs: [1, 2], voteAverage: 8.0, voteCount: 1000, popularity: 100.0, adult: false, backdropPath: "/backdrop1.jpg", originalLanguage: "en", originalTitle: "Movie 1", video: false),
            Movie(id: 2, title: "Movie 2", posterPath: "/movie2.jpg", releaseDate: "2023-01-02", overview: "Overview 2", genreIDs: [3, 4], voteAverage: 7.5, voteCount: 500, popularity: 50.0, adult: false, backdropPath: "/backdrop2.jpg", originalLanguage: "en", originalTitle: "Movie 2", video: false)
        ]
        
        mockRemoteDataSource.mockMovies = MovieListResponse(page: 1, results: expectedMovies, totalPages: 1, totalResults: 2)
        mockCachingManager.mockMovies = expectedMovies
        
        let repository = MovieListRepository(
            remoteDataSource: mockRemoteDataSource,
            localDataSource: mockLocalDataSource,
            cachingManager: mockCachingManager
        )
        
        // When
        let expectation = XCTestExpectation(description: "Fetch movies success")
        repository.fetchMovies(page: 1, forceRefresh: false)
            .sink(
                receiveCompletion: { completion in
                    if case .failure(let error) = completion {
                        XCTFail("Expected success but got error: \(error)")
                    }
                    expectation.fulfill()
                },
                receiveValue: { movies in
                    // Then
                    XCTAssertEqual(movies.results.count, expectedMovies.count)
                    XCTAssertEqual(movies.results[0].id, expectedMovies[0].id)
                    XCTAssertEqual(movies.results[1].id, expectedMovies[1].id)
                }
            )
            .store(in: &cancellables)
        
        wait(for: [expectation], timeout: 5.0)
    }
    
    func testMovieListRepositoryFetchMoviesFailure() {
        // Given
        let mockRemoteDataSource = MockMovieListRemoteDataSource()
        let mockLocalDataSource = MockMovieListLocalDataSource()
        let mockCachingManager = MockCachingManager()
        
        let expectedError = AppError.networkError("Network error")
        mockRemoteDataSource.mockError = expectedError
        
        let repository = MovieListRepository(
            remoteDataSource: mockRemoteDataSource,
            localDataSource: mockLocalDataSource,
            cachingManager: mockCachingManager
        )
        
        // When
        let expectation = XCTestExpectation(description: "Fetch movies failure")
        repository.fetchMovies(page: 1, forceRefresh: false)
            .sink(
                receiveCompletion: { completion in
                    if case .failure(let error) = completion {
                        // Then
                        XCTAssertEqual(error.localizedDescription, expectedError.localizedDescription)
                    } else {
                        XCTFail("Expected failure but got success")
                    }
                    expectation.fulfill()
                },
                receiveValue: { _ in
                    XCTFail("Expected failure but got success")
                }
            )
            .store(in: &cancellables)
        
        wait(for: [expectation], timeout: 5.0)
    }
    
    func testMovieListRepositoryFetchGenresSuccess() {
        // Given
        let mockRemoteDataSource = MockMovieListRemoteDataSource()
        let mockLocalDataSource = MockMovieListLocalDataSource()
        let mockCachingManager = MockCachingManager()
        
        let expectedGenres = [
            Genre(id: 1, name: "Action"),
            Genre(id: 2, name: "Drama"),
            Genre(id: 3, name: "Comedy")
        ]
        
        mockRemoteDataSource.mockGenres = GenreListResponse(genres: expectedGenres)
        mockCachingManager.mockGenres = expectedGenres
        
        let repository = MovieListRepository(
            remoteDataSource: mockRemoteDataSource,
            localDataSource: mockLocalDataSource,
            cachingManager: mockCachingManager
        )
        
        // When
        let expectation = XCTestExpectation(description: "Fetch genres success")
        repository.fetchGenres()
            .sink(
                receiveCompletion: { completion in
                    if case .failure(let error) = completion {
                        XCTFail("Expected success but got error: \(error)")
                    }
                    expectation.fulfill()
                },
                receiveValue: { genres in
                    // Then
                    XCTAssertEqual(genres.genres.count, expectedGenres.count)
                    XCTAssertEqual(genres.genres[0].id, expectedGenres[0].id)
                    XCTAssertEqual(genres.genres[1].id, expectedGenres[1].id)
                    XCTAssertEqual(genres.genres[2].id, expectedGenres[2].id)
                }
            )
            .store(in: &cancellables)
        
        wait(for: [expectation], timeout: 5.0)
    }
    
    // MARK: - MovieDetailsRepository Tests
    
    func testMovieDetailsRepositoryInitialization() {
        // Given
        let mockRemoteDataSource = MockMovieDetailsRemoteDataSource()
        let mockLocalDataSource = MockMovieDetailsLocalDataSource()
        let mockCachingManager = MockCachingManager()
        
        // When
        let repository = MovieDetailsRepository(
            remoteDataSource: mockRemoteDataSource,
            localDataSource: mockLocalDataSource,
            cachingManager: mockCachingManager
        )
        
        // Then
        XCTAssertNotNil(repository)
    }
    
    func testMovieDetailsRepositoryFetchMovieDetailsSuccess() {
        // Given
        let mockRemoteDataSource = MockMovieDetailsRemoteDataSource()
        let mockLocalDataSource = MockMovieDetailsLocalDataSource()
        let mockCachingManager = MockCachingManager()
        
        let expectedDetails = MovieDetails(
            id: 550,
            title: "Fight Club",
            posterPath: "/pB8BM7pdSp6B6Ih7QZ4DrQ3PmJK.jpg",
            releaseDate: "1999-10-15",
            overview: "A ticking-time-bomb insomniac and a slippery soap salesman channel primal male aggression into a shocking new form of therapy.",
            homepage: "https://www.foxmovies.com/movies/fight-club",
            budget: 63000000,
            revenue: 100853753,
            spokenLanguages: [SpokenLanguage(name: "English")],
            status: "Released",
            runtime: 139,
            genres: [Genre(id: 18, name: "Drama")],
            backdropPath: "/pB8BM7pdSp6B6Ih7QZ4DrQ3PmJK.jpg",
            voteAverage: 8.8,
            voteCount: 1000
        )
        
        mockRemoteDataSource.mockMovieDetails = expectedDetails
        mockCachingManager.mockMovieDetails = expectedDetails
        
        let repository = MovieDetailsRepository(
            remoteDataSource: mockRemoteDataSource,
            localDataSource: mockLocalDataSource,
            cachingManager: mockCachingManager
        )
        
        // When
        let expectation = XCTestExpectation(description: "Fetch movie details success")
        repository.fetchMovieDetails(id: 550, forceRefresh: false)
            .sink(
                receiveCompletion: { completion in
                    if case .failure(let error) = completion {
                        XCTFail("Expected success but got error: \(error)")
                    }
                    expectation.fulfill()
                },
                receiveValue: { details in
                    // Then
                    XCTAssertEqual(details.id, expectedDetails.id)
                    XCTAssertEqual(details.title, expectedDetails.title)
                    XCTAssertEqual(details.overview, expectedDetails.overview)
                    XCTAssertEqual(details.posterPath, expectedDetails.posterPath)
                    XCTAssertEqual(details.releaseDate, expectedDetails.releaseDate)
                    XCTAssertEqual(details.runtime, expectedDetails.runtime)
                    XCTAssertEqual(details.status, expectedDetails.status)
                    XCTAssertEqual(details.voteAverage, expectedDetails.voteAverage)
                    XCTAssertEqual(details.voteCount, expectedDetails.voteCount)
                    XCTAssertEqual(details.budget, expectedDetails.budget)
                    XCTAssertEqual(details.revenue, expectedDetails.revenue)
                    XCTAssertEqual(details.homepage, expectedDetails.homepage)
                    XCTAssertEqual(details.spokenLanguages?.count ?? 0, expectedDetails.spokenLanguages?.count ?? 0)
                    XCTAssertEqual(details.genres?.count ?? 0, expectedDetails.genres?.count ?? 0)
                }
            )
            .store(in: &cancellables)
        
        wait(for: [expectation], timeout: 5.0)
    }
    
    func testMovieDetailsRepositoryFetchMovieDetailsFailure() {
        // Given
        let mockRemoteDataSource = MockMovieDetailsRemoteDataSource()
        let mockLocalDataSource = MockMovieDetailsLocalDataSource()
        let mockCachingManager = MockCachingManager()
        
        let expectedError = AppError.networkError("Network error")
        mockRemoteDataSource.mockError = expectedError
        
        let repository = MovieDetailsRepository(
            remoteDataSource: mockRemoteDataSource,
            localDataSource: mockLocalDataSource,
            cachingManager: mockCachingManager
        )
        
        // When
        let expectation = XCTestExpectation(description: "Fetch movie details failure")
        repository.fetchMovieDetails(id: 999, forceRefresh: false)
            .sink(
                receiveCompletion: { completion in
                    if case .failure(let error) = completion {
                        // Then
                        XCTAssertEqual(error.localizedDescription, expectedError.localizedDescription)
                    } else {
                        XCTFail("Expected failure but got success")
                    }
                    expectation.fulfill()
                },
                receiveValue: { _ in
                    XCTFail("Expected failure but got success")
                }
            )
            .store(in: &cancellables)
        
        wait(for: [expectation], timeout: 5.0)
    }
}

// MARK: - Mock Classes

class MockMovieListRemoteDataSource: MovieListRemoteDataSourceProtocol {
    var mockMovies: MovieListResponse?
    var mockGenres: GenreListResponse?
    var mockError: Error?
    
    func fetchMovies(page: Int) -> AnyPublisher<MovieListResponse, Error> {
        if let error = mockError {
            return Fail(error: error).eraseToAnyPublisher()
        } else if let movies = mockMovies {
            return Just(movies)
                .setFailureType(to: Error.self)
                .eraseToAnyPublisher()
        } else {
            return Fail(error: AppError.dataError("No mock data provided"))
                .eraseToAnyPublisher()
        }
    }
    
    func fetchGenres() -> AnyPublisher<GenreListResponse, Error> {
        if let error = mockError {
            return Fail(error: error).eraseToAnyPublisher()
        } else if let genres = mockGenres {
            return Just(genres)
                .setFailureType(to: Error.self)
                .eraseToAnyPublisher()
        } else {
            return Fail(error: AppError.dataError("No mock data provided"))
                .eraseToAnyPublisher()
        }
    }
}

class MockMovieListLocalDataSource: MovieListLocalDataSourceProtocol {
    var mockMovies: [Movie]?
    var mockGenres: [Genre]?
    var mockError: Error?
    
    func fetchCachedMovies() -> AnyPublisher<[Movie], Error> {
        if let error = mockError {
            return Fail(error: error).eraseToAnyPublisher()
        } else if let movies = mockMovies {
            return Just(movies)
                .setFailureType(to: Error.self)
                .eraseToAnyPublisher()
        } else {
            return Just([])
                .setFailureType(to: Error.self)
                .eraseToAnyPublisher()
        }
    }
    
    func fetchCachedGenres() -> AnyPublisher<[Genre], Error> {
        if let error = mockError {
            return Fail(error: error).eraseToAnyPublisher()
        } else if let genres = mockGenres {
            return Just(genres)
                .setFailureType(to: Error.self)
                .eraseToAnyPublisher()
        } else {
            return Just([])
                .setFailureType(to: Error.self)
                .eraseToAnyPublisher()
        }
    }
    
    func saveMovies(_ movies: [Movie], for page: Int) -> AnyPublisher<Void, Error> {
        if let error = mockError {
            return Fail(error: error).eraseToAnyPublisher()
        } else {
            return Just(())
                .setFailureType(to: Error.self)
                .eraseToAnyPublisher()
        }
    }
    
    func saveGenres(_ genres: [Genre]) -> AnyPublisher<Void, Error> {
        if let error = mockError {
            return Fail(error: error).eraseToAnyPublisher()
        } else {
            return Just(())
                .setFailureType(to: Error.self)
                .eraseToAnyPublisher()
        }
    }
    
    func clearCache() -> AnyPublisher<Void, Error> {
        if let error = mockError {
            return Fail(error: error).eraseToAnyPublisher()
        } else {
            return Just(())
                .setFailureType(to: Error.self)
                .eraseToAnyPublisher()
        }
    }
}

class MockMovieDetailsRemoteDataSource: MovieDetailsRemoteDataSourceProtocol {
    var mockMovieDetails: MovieDetails?
    var mockError: Error?
    
    func fetchMovieDetails(id: Int) -> AnyPublisher<MovieDetails, Error> {
        if let error = mockError {
            return Fail(error: error).eraseToAnyPublisher()
        } else if let details = mockMovieDetails {
            return Just(details)
                .setFailureType(to: Error.self)
                .eraseToAnyPublisher()
        } else {
            return Fail(error: AppError.dataError("No mock data provided"))
                .eraseToAnyPublisher()
        }
    }
}

class MockMovieDetailsLocalDataSource: MovieDetailsLocalDataSourceProtocol {
    var mockMovieDetails: MovieDetails?
    var mockError: Error?
    
    func fetchCachedMovieDetails(id: Int) -> AnyPublisher<MovieDetails?, Error> {
        if let error = mockError {
            return Fail(error: error).eraseToAnyPublisher()
        } else {
            return Just(mockMovieDetails)
                .setFailureType(to: Error.self)
                .eraseToAnyPublisher()
        }
    }
    
    func saveMovieDetails(_ movieDetails: MovieDetails) -> AnyPublisher<Void, Error> {
        if let error = mockError {
            return Fail(error: error).eraseToAnyPublisher()
        } else {
            return Just(())
                .setFailureType(to: Error.self)
                .eraseToAnyPublisher()
        }
    }
}

class MockCachingManager: CachingManagerProtocol {
    var mockMovies: [Movie]?
    var mockGenres: [Genre]?
    var mockMovieDetails: MovieDetails?
    var mockError: Error?
    
    func saveMovies(_ movies: [Movie], for page: Int) -> AnyPublisher<Void, Error> {
        if let error = mockError {
            return Fail(error: error).eraseToAnyPublisher()
        } else {
            return Just(())
                .setFailureType(to: Error.self)
                .eraseToAnyPublisher()
        }
    }
    
    func fetchCachedMovies() -> AnyPublisher<[Movie], Error> {
        if let error = mockError {
            return Fail(error: error).eraseToAnyPublisher()
        } else if let movies = mockMovies {
            return Just(movies)
                .setFailureType(to: Error.self)
                .eraseToAnyPublisher()
        } else {
            return Just([])
                .setFailureType(to: Error.self)
                .eraseToAnyPublisher()
        }
    }
    
    func clearMoviesCache() -> AnyPublisher<Void, Error> {
        if let error = mockError {
            return Fail(error: error).eraseToAnyPublisher()
        } else {
            return Just(())
                .setFailureType(to: Error.self)
                .eraseToAnyPublisher()
        }
    }
    
    func saveGenres(_ genres: [Genre]) -> AnyPublisher<Void, Error> {
        if let error = mockError {
            return Fail(error: error).eraseToAnyPublisher()
        } else {
            return Just(())
                .setFailureType(to: Error.self)
                .eraseToAnyPublisher()
        }
    }
    
    func fetchCachedGenres() -> AnyPublisher<[Genre], Error> {
        if let error = mockError {
            return Fail(error: error).eraseToAnyPublisher()
        } else if let genres = mockGenres {
            return Just(genres)
                .setFailureType(to: Error.self)
                .eraseToAnyPublisher()
        } else {
            return Just([])
                .setFailureType(to: Error.self)
                .eraseToAnyPublisher()
        }
    }
    
    func clearGenresCache() -> AnyPublisher<Void, Error> {
        if let error = mockError {
            return Fail(error: error).eraseToAnyPublisher()
        } else {
            return Just(())
                .setFailureType(to: Error.self)
                .eraseToAnyPublisher()
        }
    }
    
    func saveMovieDetails(_ movieDetails: MovieDetails) -> AnyPublisher<Void, Error> {
        if let error = mockError {
            return Fail(error: error).eraseToAnyPublisher()
        } else {
            return Just(())
                .setFailureType(to: Error.self)
                .eraseToAnyPublisher()
        }
    }
    
    func fetchCachedMovieDetails(id: Int) -> AnyPublisher<MovieDetails?, Error> {
        if let error = mockError {
            return Fail(error: error).eraseToAnyPublisher()
        } else {
            return Just(mockMovieDetails)
                .setFailureType(to: Error.self)
                .eraseToAnyPublisher()
        }
    }
    
    func clearMovieDetailsCache() -> AnyPublisher<Void, Error> {
        if let error = mockError {
            return Fail(error: error).eraseToAnyPublisher()
        } else {
            return Just(())
                .setFailureType(to: Error.self)
                .eraseToAnyPublisher()
        }
    }
    
    func clearAllCache() -> AnyPublisher<Void, Error> {
        if let error = mockError {
            return Fail(error: error).eraseToAnyPublisher()
        } else {
            return Just(())
                .setFailureType(to: Error.self)
                .eraseToAnyPublisher()
        }
    }
    
    func getCacheSize() -> AnyPublisher<String, Error> {
        if let error = mockError {
            return Fail(error: error).eraseToAnyPublisher()
        } else {
            return Just("0 MB")
                .setFailureType(to: Error.self)
                .eraseToAnyPublisher()
        }
    }
} 
