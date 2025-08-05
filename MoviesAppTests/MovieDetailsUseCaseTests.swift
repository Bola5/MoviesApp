//
//  MovieDetailsUseCaseTests.swift
//  MoviesAppTests
//
//  Created by Paula Fayez on 04/08/2025.
//

import XCTest
import Combine
@testable import MoviesApp

final class MovieDetailsUseCaseTests: XCTestCase {
    private var useCase: MovieDetailsUseCase!
    private var mockRepository: MockMovieDetailsRepository!
    private var cancellables: Set<AnyCancellable>!
    
    override func setUp() {
        super.setUp()
        mockRepository = MockMovieDetailsRepository()
        useCase = MovieDetailsUseCase(repository: mockRepository)
        cancellables = Set<AnyCancellable>()
    }
    
    override func tearDown() {
        cancellables = nil
        useCase = nil
        mockRepository = nil
        super.tearDown()
    }
    
    func testFetchMovieDetailsSuccess() {
        // Given
        let movieId = 550
        let expectedDetails = MovieDetails(
            id: movieId,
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
        mockRepository.mockMovieDetails = expectedDetails
        
        // When
        let expectation = XCTestExpectation(description: "Fetch movie details")
        useCase.fetchMovieDetails(id: movieId, forceRefresh: false)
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
                }
            )
            .store(in: &cancellables)
        
        wait(for: [expectation], timeout: 5.0)
    }
    
    func testFetchMovieDetailsFailure() {
        // Given
        let movieId = 999
        let expectedError = AppError.networkError("Network error")
        mockRepository.mockError = expectedError
        
        // When
        let expectation = XCTestExpectation(description: "Fetch movie details fails")
        useCase.fetchMovieDetails(id: movieId, forceRefresh: false)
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
    
    func testFetchMovieDetailsWithForceRefresh() {
        // Given
        let movieId = 550
        let expectedDetails = MovieDetails(
            id: movieId,
            title: "Updated Movie",
            posterPath: "/updated.jpg",
            releaseDate: "2023-01-01",
            overview: "Updated overview",
            homepage: "https://example.com",
            budget: 50000000,
            revenue: 100000000,
            spokenLanguages: [SpokenLanguage(name: "English")],
            status: "Released",
            runtime: 120,
            genres: [Genre(id: 1, name: "Action")],
            backdropPath: "/updated.jpg",
            voteAverage: 7.5,
            voteCount: 500
        )
        mockRepository.mockMovieDetails = expectedDetails
        
        // When
        let expectation = XCTestExpectation(description: "Fetch movie details with force refresh")
        useCase.fetchMovieDetails(id: movieId, forceRefresh: true)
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
                }
            )
            .store(in: &cancellables)
        
        wait(for: [expectation], timeout: 5.0)
    }
    
    func testFetchMovieDetailsWithDifferentIds() {
        // Given
        let movieId1 = 550
        let movieId2 = 123
        let expectedDetails1 = MovieDetails(
            id: movieId1,
            title: "Movie 1",
            posterPath: "/movie1.jpg",
            releaseDate: "2023-01-01",
            overview: "Overview 1",
            homepage: "https://movie1.com",
            budget: 50000000,
            revenue: 100000000,
            spokenLanguages: [SpokenLanguage(name: "English")],
            status: "Released",
            runtime: 120,
            genres: [Genre(id: 1, name: "Action")],
            backdropPath: "/movie1.jpg",
            voteAverage: 8.0,
            voteCount: 1000
        )
        let expectedDetails2 = MovieDetails(
            id: movieId2,
            title: "Movie 2",
            posterPath: "/movie2.jpg",
            releaseDate: "2023-01-02",
            overview: "Overview 2",
            homepage: "https://movie2.com",
            budget: 30000000,
            revenue: 80000000,
            spokenLanguages: [SpokenLanguage(name: "English")],
            status: "Released",
            runtime: 150,
            genres: [Genre(id: 2, name: "Drama")],
            backdropPath: "/movie2.jpg",
            voteAverage: 7.5,
            voteCount: 500
        )
        
        // When & Then - Test first movie
        mockRepository.mockMovieDetails = expectedDetails1
        let expectation1 = XCTestExpectation(description: "Fetch movie 1")
        useCase.fetchMovieDetails(id: movieId1, forceRefresh: false)
            .sink(
                receiveCompletion: { completion in
                    if case .failure(let error) = completion {
                        XCTFail("Expected success but got error: \(error)")
                    }
                    expectation1.fulfill()
                },
                receiveValue: { details in
                    XCTAssertEqual(details.id, movieId1)
                    XCTAssertEqual(details.title, "Movie 1")
                }
            )
            .store(in: &cancellables)
        
        wait(for: [expectation1], timeout: 5.0)
        
        // When & Then - Test second movie
        mockRepository.mockMovieDetails = expectedDetails2
        let expectation2 = XCTestExpectation(description: "Fetch movie 2")
        useCase.fetchMovieDetails(id: movieId2, forceRefresh: false)
            .sink(
                receiveCompletion: { completion in
                    if case .failure(let error) = completion {
                        XCTFail("Expected success but got error: \(error)")
                    }
                    expectation2.fulfill()
                },
                receiveValue: { details in
                    XCTAssertEqual(details.id, movieId2)
                    XCTAssertEqual(details.title, "Movie 2")
                }
            )
            .store(in: &cancellables)
        
        wait(for: [expectation2], timeout: 5.0)
    }
}

// MARK: - Mock Repository
class MockMovieDetailsRepository: MovieDetailsRepositoryProtocol {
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
