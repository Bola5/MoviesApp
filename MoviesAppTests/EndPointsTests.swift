//
//  EndPointsTests.swift
//  MoviesAppTests
//
//  Created by Paula Fayez on 04/08/2025.
//

import XCTest
@testable import MoviesApp

final class EndPointsTests: XCTestCase {
    
    func testGenresEndpoint() {
        // When
        let url = EndPoints.genres.url
        
        // Then
        XCTAssertNotNil(url)
        XCTAssertEqual(url?.absoluteString, "https://api.themoviedb.org/3/genre/movie/list?api_key=f081f83da5065ccb2ffda6814d3a54d4")
    }
    
    func testTrendingMoviesEndpoint() {
        // Given
        let page = 1
        
        // When
        let url = EndPoints.trendingMovies(page: page).url
        
        // Then
        XCTAssertNotNil(url)
        XCTAssertEqual(url?.absoluteString, "https://api.themoviedb.org/3/trending/movie/week?page=1&api_key=f081f83da5065ccb2ffda6814d3a54d4")
    }
    
    func testTrendingMoviesEndpointWithPage2() {
        // Given
        let page = 2
        
        // When
        let url = EndPoints.trendingMovies(page: page).url
        
        // Then
        XCTAssertNotNil(url)
        XCTAssertEqual(url?.absoluteString, "https://api.themoviedb.org/3/trending/movie/week?page=2&api_key=f081f83da5065ccb2ffda6814d3a54d4")
    }
    
    func testMovieDetailsEndpoint() {
        // Given
        let movieId = 550
        
        // When
        let url = EndPoints.movieDetails(id: movieId).url
        
        // Then
        XCTAssertNotNil(url)
        XCTAssertEqual(url?.absoluteString, "https://api.themoviedb.org/3/movie/550?api_key=f081f83da5065ccb2ffda6814d3a54d4")
    }
    
    func testMovieDetailsEndpointWithDifferentId() {
        // Given
        let movieId = 12345
        
        // When
        let url = EndPoints.movieDetails(id: movieId).url
        
        // Then
        XCTAssertNotNil(url)
        XCTAssertEqual(url?.absoluteString, "https://api.themoviedb.org/3/movie/12345?api_key=f081f83da5065ccb2ffda6814d3a54d4")
    }
    
    func testBaseURLConstants() {
        // Then
        XCTAssertEqual(EndPoints.baseURL, "https://api.themoviedb.org/3")
        XCTAssertEqual(EndPoints.imageBaseURL, "https://image.tmdb.org/t/p/w500")
        XCTAssertEqual(EndPoints.apiKey, "f081f83da5065ccb2ffda6814d3a54d4")
    }
    
    func testAllEndpointsGenerateValidURLs() {
        // Test all endpoint cases
        let genresURL = EndPoints.genres.url
        let trendingURL = EndPoints.trendingMovies(page: 1).url
        let detailsURL = EndPoints.movieDetails(id: 1).url
        
        // Then
        XCTAssertNotNil(genresURL)
        XCTAssertNotNil(trendingURL)
        XCTAssertNotNil(detailsURL)
        
        // Verify they are valid URLs
        XCTAssertTrue(genresURL?.scheme == "https")
        XCTAssertTrue(trendingURL?.scheme == "https")
        XCTAssertTrue(detailsURL?.scheme == "https")
    }
} 