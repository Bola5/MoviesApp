//
//  MovieDetailsModel.swift
//  MoviesApp
//
//  Created by Paula Fayez on 04/08/2025.
//

import Foundation

// MARK: - Movie Details Model
struct MovieDetails: Identifiable, Codable, Equatable {
    let id: Int
    let title: String
    let posterPath: String?
    let releaseDate: String?
    let overview: String?
    let homepage: String?
    let budget: Int?
    let revenue: Int?
    let spokenLanguages: [SpokenLanguage]?
    let status: String?
    let runtime: Int?
    let genres: [Genre]?
    let backdropPath: String?
    let voteAverage: Double?
    let voteCount: Int?
    
    enum CodingKeys: String, CodingKey {
        case id
        case title
        case posterPath = "poster_path"
        case releaseDate = "release_date"
        case overview
        case homepage
        case budget
        case revenue
        case spokenLanguages = "spoken_languages"
        case status
        case runtime
        case genres
        case backdropPath = "backdrop_path"
        case voteAverage = "vote_average"
        case voteCount = "vote_count"
    }
    
    // Computed properties for UI
    var posterURL: URL? {
        guard let posterPath = posterPath else { return nil }
        return URL(string: "\(EndPoints.imageBaseURL)\(posterPath)")
    }
    
    var backdropURL: URL? {
        guard let backdropPath = backdropPath else { return nil }
        return URL(string: "\(EndPoints.imageBaseURL)\(backdropPath)")
    }
    
    var releaseYearMonth: String {
        guard let releaseDate = releaseDate else { return "N/A" }
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        
        if let date = formatter.date(from: releaseDate) {
            let displayFormatter = DateFormatter()
            displayFormatter.dateFormat = "MMMM yyyy"
            return displayFormatter.string(from: date)
        }
        
        return releaseDate
    }
    
    var formattedBudget: String {
        guard let budget = budget, budget > 0 else { return "N/A" }
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "USD"
        return formatter.string(from: NSNumber(value: budget)) ?? "$\(budget)"
    }
    
    var formattedRevenue: String {
        guard let revenue = revenue, revenue > 0 else { return "N/A" }
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "USD"
        return formatter.string(from: NSNumber(value: revenue)) ?? "$\(revenue)"
    }
    
    var formattedRuntime: String {
        guard let runtime = runtime, runtime > 0 else { return "N/A" }
        let hours = runtime / 60
        let minutes = runtime % 60
        return "\(hours)h \(minutes)m"
    }
    
    var spokenLanguageNames: [String] {
        return spokenLanguages?.map { $0.name } ?? []
    }
}

// MARK: - Supporting Models
struct SpokenLanguage: Codable, Equatable {
    let name: String
    
    enum CodingKeys: String, CodingKey {
        case name
    }
}
