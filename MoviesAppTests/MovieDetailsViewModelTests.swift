//
//  MovieDetailsViewModelTests.swift
//  MoviesAppTests
//
//  Created by Paula Fayez on 04/08/2025.
//

import XCTest
import Combine
@testable import MoviesApp

@MainActor
final class MovieDetailsViewModelTests: XCTestCase {
    private var viewModel: MovieDetailsViewModel!
    private var mockUseCase: MockMovieDetailsUseCase!
    private var cancellables: Set<AnyCancellable>!
    
    override func setUp() {
        super.setUp()
        mockUseCase = MockMovieDetailsUseCase()
        cancellables = Set<AnyCancellable>()
    }
    
    override func tearDown() {
        cancellables = nil
        viewModel = nil
        mockUseCase = nil
        super.tearDown()
    }
    
    func testInitialization() {
        // Given
        let movie = Movie(
            id: 550,
            title: "Fight Club",
            posterPath: "/pB8BM7pdSp6B6Ih7QZ4DrQ3PmJK.jpg",
            releaseDate: "1999-10-15",
            overview: "A ticking-time-bomb insomniac and a slippery soap salesman channel primal male aggression into a shocking new form of therapy.",
            genreIDs: [18],
            voteAverage: 8.8,
            voteCount: 1000,
            popularity: 100.0,
            adult: false,
            backdropPath: "/pB8BM7pdSp6B6Ih7QZ4DrQ3PmJK.jpg",
            originalLanguage: "en",
            originalTitle: "Fight Club",
            video: false
        )
        viewModel = MovieDetailsViewModel(movie: movie, useCase: mockUseCase)
        
        // Then
        XCTAssertNotNil(viewModel)
    }
    
    func testLoadMovieDetailsSuccess() {
        // Given
        let movie = Movie(
            id: 550,
            title: "Fight Club",
            posterPath: "/pB8BM7pdSp6B6Ih7QZ4DrQ3PmJK.jpg",
            releaseDate: "1999-10-15",
            overview: "A ticking-time-bomb insomniac and a slippery soap salesman channel primal male aggression into a shocking new form of therapy.",
            genreIDs: [18],
            voteAverage: 8.8,
            voteCount: 1000,
            popularity: 100.0,
            adult: false,
            backdropPath: "/pB8BM7pdSp6B6Ih7QZ4DrQ3PmJK.jpg",
            originalLanguage: "en",
            originalTitle: "Fight Club",
            video: false
        )
        viewModel = MovieDetailsViewModel(movie: movie, useCase: mockUseCase)
        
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
        mockUseCase.mockMovieDetails = expectedDetails
        
        // When
        let expectation = XCTestExpectation(description: "Load movie details")
        viewModel.$movieDetails
            .dropFirst() // Skip initial nil value
            .sink { details in
                // Then
                XCTAssertNotNil(details)
                XCTAssertEqual(details?.id, expectedDetails.id)
                XCTAssertEqual(details?.title, expectedDetails.title)
                XCTAssertEqual(details?.overview, expectedDetails.overview)
                XCTAssertEqual(details?.posterPath, expectedDetails.posterPath)
                XCTAssertEqual(details?.releaseDate, expectedDetails.releaseDate)
                XCTAssertEqual(details?.runtime, expectedDetails.runtime)
                XCTAssertEqual(details?.status, expectedDetails.status)
                XCTAssertEqual(details?.voteAverage, expectedDetails.voteAverage)
                XCTAssertEqual(details?.voteCount, expectedDetails.voteCount)
                XCTAssertEqual(details?.budget, expectedDetails.budget)
                XCTAssertEqual(details?.revenue, expectedDetails.revenue)
                XCTAssertEqual(details?.homepage, expectedDetails.homepage)
                expectation.fulfill()
            }
            .store(in: &cancellables)
        
        viewModel.loadMovieDetails()
        wait(for: [expectation], timeout: 5.0)
    }
    
    func testLoadMovieDetailsFailure() {
        // Given
        let movie = Movie(
            id: 999,
            title: "Non-existent Movie",
            posterPath: nil,
            releaseDate: nil,
            overview: nil,
            genreIDs: nil,
            voteAverage: nil,
            voteCount: nil,
            popularity: nil,
            adult: nil,
            backdropPath: nil,
            originalLanguage: nil,
            originalTitle: nil,
            video: nil
        )
        viewModel = MovieDetailsViewModel(movie: movie, useCase: mockUseCase)
        
        let expectedError = AppError.networkError("Network error")
        mockUseCase.mockError = expectedError
        
        // When
        let expectation = XCTestExpectation(description: "Load movie details fails")
        viewModel.$errorMessage
            .dropFirst() // Skip initial nil value
            .sink { errorMessage in
                // Then
                XCTAssertEqual(errorMessage, nil)
                expectation.fulfill()
            }
            .store(in: &cancellables)
        
        viewModel.loadMovieDetails()
        wait(for: [expectation], timeout: 5.0)
    }
    
    func testRefreshData() {
        // Given
        let movie = Movie(
            id: 550,
            title: "Fight Club",
            posterPath: "/pB8BM7pdSp6B6Ih7QZ4DrQ3PmJK.jpg",
            releaseDate: "1999-10-15",
            overview: "A ticking-time-bomb insomniac and a slippery soap salesman channel primal male aggression into a shocking new form of therapy.",
            genreIDs: [18],
            voteAverage: 8.8,
            voteCount: 1000,
            popularity: 100.0,
            adult: false,
            backdropPath: "/pB8BM7pdSp6B6Ih7QZ4DrQ3PmJK.jpg",
            originalLanguage: "en",
            originalTitle: "Fight Club",
            video: false
        )
        viewModel = MovieDetailsViewModel(movie: movie, useCase: mockUseCase)
        
        let expectedDetails = MovieDetails(
            id: 550,
            title: "Updated Fight Club",
            posterPath: "/updated.jpg",
            releaseDate: "1999-10-15",
            overview: "Updated overview",
            homepage: "https://www.foxmovies.com/movies/fight-club",
            budget: 63000000,
            revenue: 100853753,
            spokenLanguages: [SpokenLanguage(name: "English")],
            status: "Released",
            runtime: 139,
            genres: [Genre(id: 18, name: "Drama")],
            backdropPath: "/updated.jpg",
            voteAverage: 8.8,
            voteCount: 1000
        )
        mockUseCase.mockMovieDetails = expectedDetails
        
        // When
        let expectation = XCTestExpectation(description: "Refresh movie details")
        viewModel.$movieDetails
            .dropFirst() // Skip initial nil value
            .sink { details in
                // Then
                XCTAssertNotNil(details)
                XCTAssertEqual(details?.title, "Updated Fight Club")
                expectation.fulfill()
            }
            .store(in: &cancellables)
        
        viewModel.refreshData()
        wait(for: [expectation], timeout: 5.0)
    }
    
    func testLoadingState() {
        // Given
        let movie = Movie(
            id: 550,
            title: "Fight Club",
            posterPath: "/pB8BM7pdSp6B6Ih7QZ4DrQ3PmJK.jpg",
            releaseDate: "1999-10-15",
            overview: "A ticking-time-bomb insomniac and a slippery soap salesman channel primal male aggression into a shocking new form of therapy.",
            genreIDs: [18],
            voteAverage: 8.8,
            voteCount: 1000,
            popularity: 100.0,
            adult: false,
            backdropPath: "/pB8BM7pdSp6B6Ih7QZ4DrQ3PmJK.jpg",
            originalLanguage: "en",
            originalTitle: "Fight Club",
            video: false
        )
        viewModel = MovieDetailsViewModel(movie: movie, useCase: mockUseCase)
        
        // When
        let expectation = XCTestExpectation(description: "Loading state changes")
        viewModel.$isLoading
            .dropFirst() // Skip initial false value
            .sink { isLoading in
                // Then
                XCTAssertTrue(isLoading)
                expectation.fulfill()
            }
            .store(in: &cancellables)
        
        viewModel.loadMovieDetails()
        wait(for: [expectation], timeout: 5.0)
    }
    
    func testErrorStateClearedOnSuccess() {
        // Given
        let movie = Movie(
            id: 550,
            title: "Fight Club",
            posterPath: "/pB8BM7pdSp6B6Ih7QZ4DrQ3PmJK.jpg",
            releaseDate: "1999-10-15",
            overview: "A ticking-time-bomb insomniac and a slippery soap salesman channel primal male aggression into a shocking new form of therapy.",
            genreIDs: [18],
            voteAverage: 8.8,
            voteCount: 1000,
            popularity: 100.0,
            adult: false,
            backdropPath: "/pB8BM7pdSp6B6Ih7QZ4DrQ3PmJK.jpg",
            originalLanguage: "en",
            originalTitle: "Fight Club",
            video: false
        )
        viewModel = MovieDetailsViewModel(movie: movie, useCase: mockUseCase)
        
        // First set an error
        mockUseCase.mockError = AppError.networkError("Network error")
        viewModel.loadMovieDetails()
        
        // Wait for error to be set
        let errorExpectation = XCTestExpectation(description: "Error is set")
        viewModel.$errorMessage
            .dropFirst()
            .sink { errorMessage in
                errorExpectation.fulfill()
            }
            .store(in: &cancellables)
        
        wait(for: [errorExpectation], timeout: 5.0)
        
        // Then clear error and set success
        mockUseCase.mockError = nil
        mockUseCase.mockMovieDetails = MovieDetails(
            id: 550,
            title: "Fight Club",
            posterPath: "/test.jpg",
            releaseDate: "1999-10-15",
            overview: "Test overview",
            homepage: "https://example.com",
            budget: 63000000,
            revenue: 100853753,
            spokenLanguages: [SpokenLanguage(name: "English")],
            status: "Released",
            runtime: 139,
            genres: [Genre(id: 18, name: "Drama")],
            backdropPath: "/test.jpg",
            voteAverage: 8.8,
            voteCount: 1000
        )
        
        // When
        let successExpectation = XCTestExpectation(description: "Error is cleared on success")
        viewModel.$errorMessage
            .dropFirst()
            .sink { errorMessage in
                // Then
                XCTAssertNil(errorMessage)
                successExpectation.fulfill()
            }
            .store(in: &cancellables)
        
        viewModel.refreshData()
        wait(for: [successExpectation], timeout: 5.0)
    }
}

// MARK: - Mock Use Case
class MockMovieDetailsUseCase: MovieDetailsUseCaseProtocol {
    var mockMovieDetails: MovieDetails?
    var mockError: Error?
    
    func fetchMovieDetails(id: Int, forceRefresh: Bool) -> AnyPublisher<MovieDetails, Error> {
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
