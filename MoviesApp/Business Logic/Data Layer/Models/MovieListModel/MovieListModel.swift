//
//  MovieListModel.swift
//  MoviesApp
//
//  Created by Paula Fayez on 04/08/2025.
//

import Foundation

// MARK: - Movie Models
struct Movie: Identifiable, Codable, Hashable {    
    let id: Int
    let title: String
    let posterPath: String?
    let releaseDate: String?
    let overview: String?
    let genreIDs: [Int]?
    let voteAverage: Double?
    let voteCount: Int?
    let popularity: Double?
    let adult: Bool?
    let backdropPath: String?
    let originalLanguage: String?
    let originalTitle: String?
    let video: Bool?
    
    enum CodingKeys: String, CodingKey {
        case id
        case title
        case posterPath = "poster_path"
        case releaseDate = "release_date"
        case overview
        case genreIDs = "genre_ids"
        case voteAverage = "vote_average"
        case voteCount = "vote_count"
        case popularity
        case adult
        case backdropPath = "backdrop_path"
        case originalLanguage = "original_language"
        case originalTitle = "original_title"
        case video
    }
    
    init(
        id: Int,
        title: String,
        posterPath: String?,
        releaseDate: String?,
        overview: String?,
        genreIDs: [Int]?,
        voteAverage: Double?,
        voteCount: Int?,
        popularity: Double?,
        adult: Bool?,
        backdropPath: String?,
        originalLanguage: String?,
        originalTitle: String?,
        video: Bool?
    ) {
        self.id = id
        self.title = title
        self.posterPath = posterPath
        self.releaseDate = releaseDate
        self.overview = overview
        self.genreIDs = genreIDs
        self.voteAverage = voteAverage
        self.voteCount = voteCount
        self.popularity = popularity
        self.adult = adult
        self.backdropPath = backdropPath
        self.originalLanguage = originalLanguage
        self.originalTitle = originalTitle
        self.video = video
    }
    
    // Computed properties for UI
    var posterURL: URL? {
        guard let posterPath = posterPath else { return nil }
        return URL(string: "https://image.tmdb.org/t/p/w500\(posterPath)")
    }
    
    var backdropURL: URL? {
        guard let backdropPath = backdropPath else { return nil }
        return URL(string: "\(EndPoints.imageBaseURL)\(backdropPath)")
    }
    
    var releaseYear: String {
        guard let releaseDate = releaseDate else { return "N/A" }
        return String(releaseDate.prefix(4))
    }
    
    var releaseDateAsDate: Date? {
        guard let releaseDate = releaseDate else { return nil }
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.date(from: releaseDate)
    }
}

// MARK: - Genre Models
struct Genre: Identifiable, Codable, Hashable {
    let id: Int
    let name: String
}

// MARK: - API Response Models
struct MovieListResponse: Codable {
    let page: Int
    let results: [Movie]
    let totalPages: Int?
    let totalResults: Int?
    
    enum CodingKeys: String, CodingKey {
        case page
        case results
        case totalPages = "total_pages"
        case totalResults = "total_results"
    }
}

struct GenreListResponse: Codable {
    let genres: [Genre]
}
