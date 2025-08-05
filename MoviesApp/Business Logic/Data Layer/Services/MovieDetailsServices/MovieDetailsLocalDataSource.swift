//
//  MovieDetailsLocalDataSource.swift
//  MoviesApp
//
//  Created by Paula Fayez on 04/08/2025.
//

import Foundation
import CoreData
import Combine

protocol MovieDetailsLocalDataSourceProtocol {
    func fetchCachedMovieDetails(id: Int) -> AnyPublisher<MovieDetails?, Error>
    func saveMovieDetails(_ movieDetails: MovieDetails) -> AnyPublisher<Void, Error>
}

final class MovieDetailsLocalDataSource: MovieDetailsLocalDataSourceProtocol {
    private let persistentContainer: NSPersistentContainer
    
    init(persistentContainer: NSPersistentContainer = PersistenceController.shared.container) {
        self.persistentContainer = persistentContainer
    }
    
    func fetchCachedMovieDetails(id: Int) -> AnyPublisher<MovieDetails?, Error> {
        return Future<MovieDetails?, Error> { [weak self] promise in
            guard let self = self else {
                promise(.failure(AppError.dataError("LocalDataSource deallocated")))
                return
            }
            
            let context = self.persistentContainer.viewContext
            let request: NSFetchRequest<CachedMovieDetails> = CachedMovieDetails.fetchRequest()
            request.predicate = NSPredicate(format: "id == %d", id)
            request.fetchLimit = 1
            
            do {
                let cachedDetails = try context.fetch(request)
                if let cached = cachedDetails.first {
                    let movieDetails = self.convertToMovieDetails(cached)
                    promise(.success(movieDetails))
                } else {
                    promise(.success(nil))
                }
            } catch {
                promise(.failure(AppError.dataError("Failed to fetch cached movie details: \(error.localizedDescription)")))
            }
        }
        .eraseToAnyPublisher()
    }
    
    func saveMovieDetails(_ movieDetails: MovieDetails) -> AnyPublisher<Void, Error> {
        return Future<Void, Error> { [weak self] promise in
            guard let self = self else {
                promise(.failure(AppError.dataError("LocalDataSource deallocated")))
                return
            }
            
            let context = self.persistentContainer.newBackgroundContext()
            
            context.perform {
                do {
                    // Check if movie details already exist
                    let request: NSFetchRequest<CachedMovieDetails> = CachedMovieDetails.fetchRequest()
                    request.predicate = NSPredicate(format: "id == %d", movieDetails.id)
                    request.fetchLimit = 1
                    
                    let existing = try context.fetch(request)
                    let cachedDetails: CachedMovieDetails
                    
                    if let existingDetails = existing.first {
                        cachedDetails = existingDetails
                    } else {
                        cachedDetails = CachedMovieDetails(context: context)
                    }
                    
                    self.updateCachedMovieDetails(cachedDetails, with: movieDetails)
                    
                    try context.save()
                    promise(.success(()))
                } catch {
                    promise(.failure(AppError.dataError("Failed to save movie details: \(error.localizedDescription)")))
                }
            }
        }
        .eraseToAnyPublisher()
    }
    
    // MARK: - Private Helper Methods
    
    private func convertToMovieDetails(_ cached: CachedMovieDetails) -> MovieDetails {
        let spokenLanguages = cached.spokenLanguages?.components(separatedBy: ",").map { SpokenLanguage(name: $0.trimmingCharacters(in: .whitespaces)) } ?? []
        let genres: [Genre] = cached.genreIds?.components(separatedBy: ",").compactMap { genreIdString in
            guard let genreId = Int(genreIdString.trimmingCharacters(in: .whitespaces)) else { return nil }
            // You might want to fetch the actual genre name from cached genres
            return Genre(id: genreId, name: "")
        } ?? []
        
        return MovieDetails(
            id: Int(cached.id),
            title: cached.title ?? "",
            posterPath: cached.posterPath,
            releaseDate: cached.releaseDate,
            overview: cached.overview,
            homepage: cached.homepage,
            budget: cached.budget > 0 ? Int(cached.budget) : nil,
            revenue: cached.revenue > 0 ? Int(cached.revenue) : nil,
            spokenLanguages: spokenLanguages,
            status: cached.status,
            runtime: cached.runtime > 0 ? Int(cached.runtime) : nil,
            genres: genres,
            backdropPath: cached.backdropPath,
            voteAverage: cached.voteAverage,
            voteCount: Int(cached.voteCount)
        )
    }
    
    private func updateCachedMovieDetails(_ cached: CachedMovieDetails, with details: MovieDetails) {
        cached.id = Int32(details.id)
        cached.title = details.title
        cached.posterPath = details.posterPath
        cached.releaseDate = details.releaseDate
        cached.overview = details.overview
        cached.homepage = details.homepage
        cached.budget = Int64(details.budget ?? 0)
        cached.revenue = Int64(details.revenue ?? 0)
        cached.spokenLanguages = details.spokenLanguages?.map { $0.name }.joined(separator: ",")
        cached.status = details.status
        cached.runtime = Int16(details.runtime ?? 0)
        cached.genreIds = details.genres?.map { String($0.id) }.joined(separator: ",")
        cached.backdropPath = details.backdropPath
        cached.voteAverage = details.voteAverage ?? 0.0
        cached.voteCount = Int32(details.voteCount ?? 0)
    }
}