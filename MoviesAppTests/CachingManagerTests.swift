//
//  CachingManagerTests.swift
//  MoviesAppTests
//
//  Created by Paula Fayez on 04/08/2025.
//

import XCTest
import CoreData
import Combine
@testable import MoviesApp

final class CachingManagerTests: XCTestCase {
    private var cachingManager: CachingManager!
    private var cancellables: Set<AnyCancellable>!
    
    override func setUp() {
        super.setUp()
        cachingManager = CachingManager.shared
        cancellables = Set<AnyCancellable>()
    }
    
    override func tearDown() {
        cancellables = nil
        super.tearDown()
    }
    
    func testCachingManagerInitialization() {
        // Then
        XCTAssertNotNil(cachingManager)
    }
    
    func testSaveMovies() {
        // Given
        let movies = [
            Movie(id: 1, title: "Test Movie 1", posterPath: "/test1.jpg", releaseDate: "2023-01-01", overview: "Test overview 1", genreIDs: [1, 2], voteAverage: 8.0, voteCount: 1000, popularity: 100.0, adult: false, backdropPath: "/backdrop1.jpg", originalLanguage: "en", originalTitle: "Test Movie 1", video: false),
            Movie(id: 2, title: "Test Movie 2", posterPath: "/test2.jpg", releaseDate: "2023-01-02", overview: "Test overview 2", genreIDs: [3, 4], voteAverage: 7.5, voteCount: 500, popularity: 50.0, adult: false, backdropPath: "/backdrop2.jpg", originalLanguage: "en", originalTitle: "Test Movie 2", video: false)
        ]
        
        // When
        let expectation = XCTestExpectation(description: "Save movies")
        cachingManager.saveMovies(movies, for: 1)
            .sink(
                receiveCompletion: { completion in
                    if case .failure(let error) = completion {
                        XCTFail("Save failed: \(error)")
                    }
                    expectation.fulfill()
                },
                receiveValue: { _ in
                    // Success
                }
            )
            .store(in: &cancellables)
        
        wait(for: [expectation], timeout: 5.0)
    }
    
    func testFetchCachedMovies() {
        // Given
        let movies = [
            Movie(id: 3, title: "Test Movie 3", posterPath: "/test3.jpg", releaseDate: "2023-01-03", overview: "Test overview 3", genreIDs: [5, 6], voteAverage: 8.5, voteCount: 1500, popularity: 150.0, adult: false, backdropPath: "/backdrop3.jpg", originalLanguage: "en", originalTitle: "Test Movie 3", video: false)
        ]
        
        // First save movies
        let saveExpectation = XCTestExpectation(description: "Save movies")
        cachingManager.saveMovies(movies, for: 1)
            .sink(
                receiveCompletion: { completion in
                    if case .failure(let error) = completion {
                        XCTFail("Save failed: \(error)")
                    }
                    saveExpectation.fulfill()
                },
                receiveValue: { _ in }
            )
            .store(in: &cancellables)
        
        wait(for: [saveExpectation], timeout: 5.0)
        
        // When
        let fetchExpectation = XCTestExpectation(description: "Fetch cached movies")
        cachingManager.fetchCachedMovies()
            .sink(
                receiveCompletion: { completion in
                    if case .failure(let error) = completion {
                        XCTFail("Fetch failed: \(error)")
                    }
                    fetchExpectation.fulfill()
                },
                receiveValue: { movies in
                    // Then
                    XCTAssertFalse(movies.isEmpty)
                    XCTAssertTrue(movies.contains { $0.id == 3 })
                }
            )
            .store(in: &cancellables)
        
        wait(for: [fetchExpectation], timeout: 5.0)
    }
    
    func testSaveGenres() {
        // Given
        let genres = [
            Genre(id: 1, name: "Action"),
            Genre(id: 2, name: "Drama"),
            Genre(id: 3, name: "Comedy")
        ]
        
        // When
        let expectation = XCTestExpectation(description: "Save genres")
        cachingManager.saveGenres(genres)
            .sink(
                receiveCompletion: { completion in
                    if case .failure(let error) = completion {
                        XCTFail("Save failed: \(error)")
                    }
                    expectation.fulfill()
                },
                receiveValue: { _ in }
            )
            .store(in: &cancellables)
        
        wait(for: [expectation], timeout: 5.0)
    }
    
    func testFetchCachedGenres() {
        // Given
        let genres = [
            Genre(id: 4, name: "Thriller"),
            Genre(id: 5, name: "Romance")
        ]
        
        // First save genres
        let saveExpectation = XCTestExpectation(description: "Save genres")
        cachingManager.saveGenres(genres)
            .sink(
                receiveCompletion: { completion in
                    if case .failure(let error) = completion {
                        XCTFail("Save failed: \(error)")
                    }
                    saveExpectation.fulfill()
                },
                receiveValue: { _ in }
            )
            .store(in: &cancellables)
        
        wait(for: [saveExpectation], timeout: 5.0)
        
        // When
        let fetchExpectation = XCTestExpectation(description: "Fetch cached genres")
        cachingManager.fetchCachedGenres()
            .sink(
                receiveCompletion: { completion in
                    if case .failure(let error) = completion {
                        XCTFail("Fetch failed: \(error)")
                    }
                    fetchExpectation.fulfill()
                },
                receiveValue: { genres in
                    // Then
                    XCTAssertFalse(genres.isEmpty)
                    XCTAssertTrue(genres.contains { $0.id == 4 })
                    XCTAssertTrue(genres.contains { $0.id == 5 })
                }
            )
            .store(in: &cancellables)
        
        wait(for: [fetchExpectation], timeout: 5.0)
    }
    
    func testSaveMovieDetails() {
        // Given
        let movieDetails = MovieDetails(
            id: 2,
            title: "Test Movie",
            posterPath: "/test.jpg",
            releaseDate: "2023-01-01",
            overview: "Test overview",
            homepage: "https://example2.com",
            budget: 30000000,
            revenue: 80000000,
            spokenLanguages: [SpokenLanguage(name: "English")],
            status: "Released",
            runtime: 90,
            genres: [Genre(id: 2, name: "Drama")],
            backdropPath: "/backdrop2.jpg",
            voteAverage: 6.5,
            voteCount: 300
        )
        
        // When
        let expectation = XCTestExpectation(description: "Save movie details")
        cachingManager.saveMovieDetails(movieDetails)
            .sink(
                receiveCompletion: { completion in
                    if case .failure(let error) = completion {
                        XCTFail("Save failed: \(error)")
                    }
                    expectation.fulfill()
                },
                receiveValue: { _ in }
            )
            .store(in: &cancellables)
        
        wait(for: [expectation], timeout: 5.0)
    }
    
    func testFetchCachedMovieDetails() {
        // Given
        let movieDetails = MovieDetails(
            id: 2,
            title: "Test Movie Details 2",
            posterPath: "Test overview 2",
            releaseDate: "/test2.jpg",
            overview: "2023-01-02",
            homepage: "Released",
            budget: 100,
            revenue: 7,
            spokenLanguages: [SpokenLanguage(name: "Test")],
            status: "test",
            runtime: 8000000,
            genres: [Genre(id: 2, name: "Drama")],
            backdropPath: "tesrt",
            voteAverage: 11.1,
            voteCount: 1
        )
        
        // First save movie details
        let saveExpectation = XCTestExpectation(description: "Save movie details")
        cachingManager.saveMovieDetails(movieDetails)
            .sink(
                receiveCompletion: { completion in
                    if case .failure(let error) = completion {
                        XCTFail("Save failed: \(error)")
                    }
                    saveExpectation.fulfill()
                },
                receiveValue: { _ in }
            )
            .store(in: &cancellables)
        
        wait(for: [saveExpectation], timeout: 5.0)
        
        // When
        let fetchExpectation = XCTestExpectation(description: "Fetch cached movie details")
        cachingManager.fetchCachedMovieDetails(id: 2)
            .sink(
                receiveCompletion: { completion in
                    if case .failure(let error) = completion {
                        XCTFail("Fetch failed: \(error)")
                    }
                    fetchExpectation.fulfill()
                },
                receiveValue: { details in
                    // Then
                    XCTAssertNotNil(details)
                    XCTAssertEqual(details?.id, 2)
                    XCTAssertEqual(details?.title, "Test Movie Details 2")
                }
            )
            .store(in: &cancellables)
        
        wait(for: [fetchExpectation], timeout: 5.0)
    }
    
    func testClearAllCache() {
        // When
        let expectation = XCTestExpectation(description: "Clear all cache")
        cachingManager.clearAllCache()
            .sink(
                receiveCompletion: { completion in
                    if case .failure(let error) = completion {
                        XCTFail("Clear cache failed: \(error)")
                    }
                    expectation.fulfill()
                },
                receiveValue: { _ in }
            )
            .store(in: &cancellables)
        
        wait(for: [expectation], timeout: 5.0)
    }
    
    func testGetCacheSize() {
        // When
        let expectation = XCTestExpectation(description: "Get cache size")
        cachingManager.getCacheSize()
            .sink(
                receiveCompletion: { completion in
                    if case .failure(let error) = completion {
                        XCTFail("Get cache size failed: \(error)")
                    }
                    expectation.fulfill()
                },
                receiveValue: { size in
                    // Then
                    XCTAssertNotNil(size)
                    XCTAssertFalse(size.isEmpty)
                }
            )
            .store(in: &cancellables)
        
        wait(for: [expectation], timeout: 5.0)
    }
} 
