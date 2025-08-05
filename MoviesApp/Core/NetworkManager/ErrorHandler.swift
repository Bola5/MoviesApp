//
//  ErrorHandler.swift
//  MoviesApp
//
//  Created by Paula Fayez on 04/08/2025.
//

import Foundation

enum AppError: Error, LocalizedError, Equatable, Hashable {
    case networkError(String)
    case decodingError(String)
    case dataError(String)
    
    var errorDescription: String? {
        switch self {
        case .networkError(let message):
            return "Network Error: \(message)"
        case .decodingError(let message):
            return "Data Error: \(message)"
        case .dataError(let message):
            return "Data Error: \(message)"
        }
    }
}