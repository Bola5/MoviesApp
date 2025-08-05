//
//  ModelTests.swift
//  MoviesAppTests
//
//  Created by Paula Fayez on 04/08/2025.
//

import XCTest
@testable import MoviesApp

final class ModelTests: XCTestCase {
    
    // MARK: - Movie Model Tests
    
    func testMovieInitialization() {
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
        
        // Then
        XCTAssertEqual(movie.id, 550)
        XCTAssertEqual(movie.title, "Fight Club")
        XCTAssertEqual(movie.posterPath, "/pB8BM7pdSp6B6Ih7QZ4DrQ3PmJK.jpg")
        XCTAssertEqual(movie.releaseDate, "1999-10-15")
        XCTAssertEqual(movie.overview, "A ticking-time-bomb insomniac and a slippery soap salesman channel primal male aggression into a shocking new form of therapy.")
        XCTAssertEqual(movie.genreIDs, [18])
        XCTAssertEqual(movie.voteAverage, 8.8)
        XCTAssertEqual(movie.voteCount, 1000)
        XCTAssertEqual(movie.popularity, 100.0)
        XCTAssertEqual(movie.adult, false)
        XCTAssertEqual(movie.backdropPath, "/pB8BM7pdSp6B6Ih7QZ4DrQ3PmJK.jpg")
        XCTAssertEqual(movie.originalLanguage, "en")
        XCTAssertEqual(movie.originalTitle, "Fight Club")
        XCTAssertEqual(movie.video, false)
    }
    
    func testMovieWithOptionalValues() {
        // Given
        let movie = Movie(
            id: 1,
            title: "Test Movie",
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
        
        // Then
        XCTAssertEqual(movie.id, 1)
        XCTAssertEqual(movie.title, "Test Movie")
        XCTAssertNil(movie.posterPath)
        XCTAssertNil(movie.releaseDate)
        XCTAssertNil(movie.overview)
        XCTAssertNil(movie.genreIDs)
        XCTAssertNil(movie.voteAverage)
        XCTAssertNil(movie.voteCount)
        XCTAssertNil(movie.popularity)
        XCTAssertNil(movie.adult)
        XCTAssertNil(movie.backdropPath)
        XCTAssertNil(movie.originalLanguage)
        XCTAssertNil(movie.originalTitle)
        XCTAssertNil(movie.video)
    }
    
    func testMovieEquality() {
        // Given
        let movie1 = Movie(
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
        
        let movie2 = Movie(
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
        
        let movie3 = Movie(
            id: 551,
            title: "Different Movie",
            posterPath: "/different.jpg",
            releaseDate: "2000-01-01",
            overview: "Different overview",
            genreIDs: [19],
            voteAverage: 7.5,
            voteCount: 500,
            popularity: 50.0,
            adult: false,
            backdropPath: "/different.jpg",
            originalLanguage: "en",
            originalTitle: "Different Movie",
            video: false
        )
        
        // Then
        XCTAssertEqual(movie1, movie2)
        XCTAssertNotEqual(movie1, movie3)
    }
    
    func testMovieHashable() {
        // Given
        let movie1 = Movie(id: 1, title: "Movie 1", posterPath: nil, releaseDate: nil, overview: nil, genreIDs: nil, voteAverage: nil, voteCount: nil, popularity: nil, adult: nil, backdropPath: nil, originalLanguage: nil, originalTitle: nil, video: nil)
        let movie2 = Movie(id: 2, title: "Movie 2", posterPath: nil, releaseDate: nil, overview: nil, genreIDs: nil, voteAverage: nil, voteCount: nil, popularity: nil, adult: nil, backdropPath: nil, originalLanguage: nil, originalTitle: nil, video: nil)
        let movie3 = Movie(id: 1, title: "Movie 1", posterPath: nil, releaseDate: nil, overview: nil, genreIDs: nil, voteAverage: nil, voteCount: nil, popularity: nil, adult: nil, backdropPath: nil, originalLanguage: nil, originalTitle: nil, video: nil)
        
        // When
        let set: Set<Movie> = [movie1, movie2, movie3]
        
        // Then
        XCTAssertEqual(set.count, 2) // movie1 and movie3 are equal
    }
    
    // MARK: - Genre Model Tests
    
    func testGenreInitialization() {
        // Given
        let genre = Genre(id: 18, name: "Drama")
        
        // Then
        XCTAssertEqual(genre.id, 18)
        XCTAssertEqual(genre.name, "Drama")
    }
    
    func testGenreEquality() {
        // Given
        let genre1 = Genre(id: 18, name: "Drama")
        let genre2 = Genre(id: 18, name: "Drama")
        let genre3 = Genre(id: 19, name: "Action")
        
        // Then
        XCTAssertEqual(genre1, genre2)
        XCTAssertNotEqual(genre1, genre3)
    }
    
    func testGenreHashable() {
        // Given
        let genre1 = Genre(id: 1, name: "Action")
        let genre2 = Genre(id: 2, name: "Drama")
        let genre3 = Genre(id: 1, name: "Action")
        
        // When
        let set: Set<Genre> = [genre1, genre2, genre3]
        
        // Then
        XCTAssertEqual(set.count, 2) // genre1 and genre3 are equal
    }
    
    // MARK: - MovieDetails Model Tests
    
    func testMovieDetailsInitialization() {
        // Given
        let movieDetails = MovieDetails(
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
        
        // Then
        XCTAssertEqual(movieDetails.id, 550)
        XCTAssertEqual(movieDetails.title, "Fight Club")
        XCTAssertEqual(movieDetails.overview, "A ticking-time-bomb insomniac and a slippery soap salesman channel primal male aggression into a shocking new form of therapy.")
        XCTAssertEqual(movieDetails.posterPath, "/pB8BM7pdSp6B6Ih7QZ4DrQ3PmJK.jpg")
        XCTAssertEqual(movieDetails.releaseDate, "1999-10-15")
        XCTAssertEqual(movieDetails.runtime, 139)
        XCTAssertEqual(movieDetails.status, "Released")
        XCTAssertEqual(movieDetails.voteAverage, 8.8)
        XCTAssertEqual(movieDetails.voteCount, 1000)
        XCTAssertEqual(movieDetails.budget, 63000000)
        XCTAssertEqual(movieDetails.revenue, 100853753)
        XCTAssertEqual(movieDetails.homepage, "https://www.foxmovies.com/movies/fight-club")
        XCTAssertEqual(movieDetails.spokenLanguages?.count, 1)
        XCTAssertEqual(movieDetails.genres?.count, 1)
    }
    
    func testMovieDetailsEquality() {
        // Given
        let details1 = MovieDetails(
            id: 550,
            title: "Fight Club",
            posterPath: "/poster.jpg",
            releaseDate: "1999-10-15",
            overview: "Overview",
            homepage: "https://example.com",
            budget: 63000000,
            revenue: 100853753,
            spokenLanguages: [SpokenLanguage(name: "English")],
            status: "Released",
            runtime: 139,
            genres: [Genre(id: 18, name: "Drama")],
            backdropPath: "/backdrop.jpg",
            voteAverage: 8.8,
            voteCount: 1000
        )
        
        let details2 = MovieDetails(
            id: 550,
            title: "Fight Club",
            posterPath: "/poster.jpg",
            releaseDate: "1999-10-15",
            overview: "Overview",
            homepage: "https://example.com",
            budget: 63000000,
            revenue: 100853753,
            spokenLanguages: [SpokenLanguage(name: "English")],
            status: "Released",
            runtime: 139,
            genres: [Genre(id: 18, name: "Drama")],
            backdropPath: "/backdrop.jpg",
            voteAverage: 8.8,
            voteCount: 1000
        )
        
        let details3 = MovieDetails(
            id: 551,
            title: "Different Movie",
            posterPath: "/different.jpg",
            releaseDate: "2000-01-01",
            overview: "Different overview",
            homepage: "https://different.com",
            budget: 50000000,
            revenue: 80000000,
            spokenLanguages: [SpokenLanguage(name: "English")],
            status: "Released",
            runtime: 120,
            genres: [Genre(id: 19, name: "Action")],
            backdropPath: "/different.jpg",
            voteAverage: 7.5,
            voteCount: 500
        )
        
        // Then
        XCTAssertEqual(details1, details2)
        XCTAssertNotEqual(details1, details3)
    }
    
    // MARK: - SpokenLanguage Model Tests
    
    func testSpokenLanguageInitialization() {
        // Given
        let spokenLanguage = SpokenLanguage(name: "English")
        
        // Then
        XCTAssertEqual(spokenLanguage.name, "English")
    }
    
    func testSpokenLanguageEquality() {
        // Given
        let language1 = SpokenLanguage(name: "English")
        let language2 = SpokenLanguage(name: "English")
        let language3 = SpokenLanguage(name: "Spanish")
        
        // Then
        XCTAssertEqual(language1, language2)
        XCTAssertNotEqual(language1, language3)
    }
    
    // MARK: - MovieListResponse Model Tests
    
    func testMovieListResponseInitialization() {
        // Given
        let movies = [
            Movie(id: 1, title: "Movie 1", posterPath: "/movie1.jpg", releaseDate: "2023-01-01", overview: "Overview 1", genreIDs: [1, 2], voteAverage: 8.0, voteCount: 1000, popularity: 100.0, adult: false, backdropPath: "/backdrop1.jpg", originalLanguage: "en", originalTitle: "Movie 1", video: false),
            Movie(id: 2, title: "Movie 2", posterPath: "/movie2.jpg", releaseDate: "2023-01-02", overview: "Overview 2", genreIDs: [3, 4], voteAverage: 7.5, voteCount: 500, popularity: 50.0, adult: false, backdropPath: "/backdrop2.jpg", originalLanguage: "en", originalTitle: "Movie 2", video: false)
        ]
        
        let response = MovieListResponse(
            page: 1,
            results: movies,
            totalPages: 10,
            totalResults: 200
        )
        
        // Then
        XCTAssertEqual(response.page, 1)
        XCTAssertEqual(response.results.count, 2)
        XCTAssertEqual(response.totalPages, 10)
        XCTAssertEqual(response.totalResults, 200)
    }
    
    func testMovieListResponseWithOptionalValues() {
        // Given
        let response = MovieListResponse(
            page: 1,
            results: [],
            totalPages: nil,
            totalResults: nil
        )
        
        // Then
        XCTAssertEqual(response.page, 1)
        XCTAssertEqual(response.results.count, 0)
        XCTAssertNil(response.totalPages)
        XCTAssertNil(response.totalResults)
    }
    
    // MARK: - GenreListResponse Model Tests
    
    func testGenreListResponseInitialization() {
        // Given
        let genres = [
            Genre(id: 1, name: "Action"),
            Genre(id: 2, name: "Drama"),
            Genre(id: 3, name: "Comedy")
        ]
        
        let response = GenreListResponse(genres: genres)
        
        // Then
        XCTAssertEqual(response.genres.count, 3)
        XCTAssertEqual(response.genres[0].id, 1)
        XCTAssertEqual(response.genres[1].id, 2)
        XCTAssertEqual(response.genres[2].id, 3)
    }
} 