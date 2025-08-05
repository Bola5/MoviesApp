//
//  MovieRouterTests.swift
//  MoviesAppTests
//
//  Created by Paula Fayez on 04/08/2025.
//

import XCTest
import Combine
@testable import MoviesApp

@MainActor
final class MovieRouterTests: XCTestCase {
    private var router: MovieRouter!
    private var cancellables: Set<AnyCancellable>!
    
    override func setUp() {
        super.setUp()
        router = MovieRouter()
        cancellables = Set<AnyCancellable>()
    }
    
    override func tearDown() {
        cancellables = nil
        router = nil
        super.tearDown()
    }
    
    func testRouterInitialization() {
        // Then
        XCTAssertNotNil(router)
        XCTAssertTrue(router.path.isEmpty)
    }
    
    func testNavigateToMovieDetails() {
        // Given
        let movie = Movie(
            id: 1,
            title: "Test Movie",
            posterPath: "/test.jpg",
            releaseDate: "2023-01-01",
            overview: "Test overview",
            genreIDs: [1, 2],
            voteAverage: 8.5,
            voteCount: 1000,
            popularity: 100.0,
            adult: false,
            backdropPath: "/backdrop.jpg",
            originalLanguage: "en",
            originalTitle: "Test Movie",
            video: false
        )
        
        // When
        router.navigateToMovieDetails(movie: movie)
        
        // Then
        XCTAssertFalse(router.path.isEmpty)
        XCTAssertEqual(router.path.count, 1)
    }
    
    func testNavigateBack() {
        // Given
        let movie = Movie(
            id: 1,
            title: "Test Movie",
            posterPath: "/test.jpg",
            releaseDate: "2023-01-01",
            overview: "Test overview",
            genreIDs: [1, 2],
            voteAverage: 8.5,
            voteCount: 1000,
            popularity: 100.0,
            adult: false,
            backdropPath: "/backdrop.jpg",
            originalLanguage: "en",
            originalTitle: "Test Movie",
            video: false
        )
        router.navigateToMovieDetails(movie: movie)
        XCTAssertEqual(router.path.count, 1)
        
        // When
        router.navigateBack()
        
        // Then
        XCTAssertTrue(router.path.isEmpty)
    }
    
    func testNavigateBackWithEmptyPath() {
        // Given
        XCTAssertTrue(router.path.isEmpty)
        
        // When
        router.navigateBack()
        
        // Then
        XCTAssertTrue(router.path.isEmpty)
    }
    
    func testClearNavigation() {
        // Given
        let movie = Movie(
            id: 1,
            title: "Test Movie",
            posterPath: "/test.jpg",
            releaseDate: "2023-01-01",
            overview: "Test overview",
            genreIDs: [1, 2],
            voteAverage: 8.5,
            voteCount: 1000,
            popularity: 100.0,
            adult: false,
            backdropPath: "/backdrop.jpg",
            originalLanguage: "en",
            originalTitle: "Test Movie",
            video: false
        )
        router.navigateToMovieDetails(movie: movie)
        XCTAssertEqual(router.path.count, 1)
        
        // When
        router.clearNavigation()
        
        // Then
        XCTAssertTrue(router.path.isEmpty)
    }
    
    func testMultipleNavigationSteps() {
        // Given
        let movie1 = Movie(id: 1, title: "Movie 1", posterPath: nil, releaseDate: nil, overview: nil, genreIDs: nil, voteAverage: nil, voteCount: nil, popularity: nil, adult: nil, backdropPath: nil, originalLanguage: nil, originalTitle: nil, video: nil)
        let movie2 = Movie(id: 2, title: "Movie 2", posterPath: nil, releaseDate: nil, overview: nil, genreIDs: nil, voteAverage: nil, voteCount: nil, popularity: nil, adult: nil, backdropPath: nil, originalLanguage: nil, originalTitle: nil, video: nil)
        
        // When
        router.navigateToMovieDetails(movie: movie1)
        router.navigateToMovieDetails(movie: movie2)
        
        // Then
        XCTAssertEqual(router.path.count, 2)
        
        // When
        router.navigateBack()
        
        // Then
        XCTAssertEqual(router.path.count, 1)
    }
} 