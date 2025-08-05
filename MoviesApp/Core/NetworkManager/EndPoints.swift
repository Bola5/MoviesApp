//
//  EndPoints.swift
//  MoviesApp
//
//  Created by Paula Fayez on 04/08/2025.
//

import Foundation

enum EndPoints {
    static let baseURL = "https://api.themoviedb.org/3"
    static let imageBaseURL = "https://image.tmdb.org/t/p/w500"
    static let apiKey = "f081f83da5065ccb2ffda6814d3a54d4"
    
    case genres
    case trendingMovies(page: Int)
    case movieDetails(id: Int)
    
    var url: URL? {
        switch self {
        case .genres:
            return URL(string: "\(EndPoints.baseURL)/genre/movie/list?api_key=\(EndPoints.apiKey)")
        case .trendingMovies(let page):
            return URL(string: "\(EndPoints.baseURL)/trending/movie/week?page=\(page)&api_key=\(EndPoints.apiKey)")
        case .movieDetails(let id):
            return URL(string: "\(EndPoints.baseURL)/movie/\(id)?api_key=\(EndPoints.apiKey)")
        }
    }
}