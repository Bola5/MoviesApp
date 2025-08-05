//
//  CachingManager.swift
//  MoviesApp
//
//  Created by Paula Fayez on 04/08/2025.
//

import Foundation
import CoreData
import Combine

protocol CachingManagerProtocol {
    // Movie caching
    func saveMovies(_ movies: [Movie], for page: Int) -> AnyPublisher<Void, Error>
    func fetchCachedMovies() -> AnyPublisher<[Movie], Error>
    func clearMoviesCache() -> AnyPublisher<Void, Error>
    
    // Genre caching
    func saveGenres(_ genres: [Genre]) -> AnyPublisher<Void, Error>
    func fetchCachedGenres() -> AnyPublisher<[Genre], Error>
    func clearGenresCache() -> AnyPublisher<Void, Error>
    
    // Movie details caching
    func saveMovieDetails(_ details: MovieDetails) -> AnyPublisher<Void, Error>
    func fetchCachedMovieDetails(id: Int) -> AnyPublisher<MovieDetails?, Error>
    func clearMovieDetailsCache() -> AnyPublisher<Void, Error>
    
    // General cache management
    func clearAllCache() -> AnyPublisher<Void, Error>
    func getCacheSize() -> AnyPublisher<String, Error>
}

final class CachingManager: CachingManagerProtocol {
    static let shared = CachingManager()
    
    private let container: NSPersistentContainer
    private let context: NSManagedObjectContext
    
    private init() {
        self.container = PersistenceController.shared.container
        self.context = container.viewContext
    }
    
    // MARK: - Movie Caching
    
    func saveMovies(_ movies: [Movie], for page: Int) -> AnyPublisher<Void, Error> {
        Future<Void, Error> { [weak self] promise in
            guard let self = self else {
                promise(.failure(AppError.dataError("CachingManager deallocated")))
                return
            }
            
            self.context.perform {
                do {
                    
                    if page == 1 {
                        let fetchRequest: NSFetchRequest<CachedMovie> = CachedMovie.fetchRequest()
                        let existingMovies = try self.context.fetch(fetchRequest)
                        existingMovies.forEach { self.context.delete($0) }
                    }
                    
                    // Save new movies
                    for movie in movies {
                        let cachedMovie = CachedMovie(context: self.context)
                        self.updateCachedMovie(cachedMovie, with: movie)
                    }
                    
                    try self.context.save()
                    promise(.success(()))
                } catch {
                    promise(.failure(AppError.dataError("Failed to save movies: \(error.localizedDescription)")))
                }
            }
        }
        .eraseToAnyPublisher()
    }
    
    func fetchCachedMovies() -> AnyPublisher<[Movie], Error> {
        Future<[Movie], Error> { [weak self] promise in
            guard let self = self else {
                promise(.failure(AppError.dataError("CachingManager deallocated")))
                return
            }
            
            self.context.perform {
                do {
                    let fetchRequest: NSFetchRequest<CachedMovie> = CachedMovie.fetchRequest()
                    fetchRequest.sortDescriptors = [NSSortDescriptor(key: "popularity", ascending: false)]
                    
                    let cachedMovies = try self.context.fetch(fetchRequest)
                    let movies = cachedMovies.map { self.convertToMovie($0) }
                    promise(.success(movies))
                } catch {
                    promise(.failure(AppError.dataError("Failed to fetch cached movies: \(error.localizedDescription)")))
                }
            }
        }
        .eraseToAnyPublisher()
    }
    
    func clearMoviesCache() -> AnyPublisher<Void, Error> {
        Future<Void, Error> { [weak self] promise in
            guard let self = self else {
                promise(.failure(AppError.dataError("CachingManager deallocated")))
                return
            }
            
            self.context.perform {
                do {
                    let fetchRequest: NSFetchRequest<CachedMovie> = CachedMovie.fetchRequest()
                    let cachedMovies = try self.context.fetch(fetchRequest)
                    cachedMovies.forEach { self.context.delete($0) }
                    
                    try self.context.save()
                    promise(.success(()))
                } catch {
                    promise(.failure(AppError.dataError("Failed to clear movies cache: \(error.localizedDescription)")))
                }
            }
        }
        .eraseToAnyPublisher()
    }
    
    // MARK: - Genre Caching
    func saveGenres(_ genres: [Genre]) -> AnyPublisher<Void, Error> {
        Future<Void, Error> { [weak self] promise in
            guard let self = self else {
                promise(.failure(AppError.dataError("CachingManager deallocated")))
                return
            }
            
            self.context.perform {
                do {
                    let fetchRequest: NSFetchRequest<CachedGenre> = CachedGenre.fetchRequest()
                    let existingGenres = try self.context.fetch(fetchRequest)
                    existingGenres.forEach { self.context.delete($0) }
                    
                    for genre in genres {
                        let cachedGenre = CachedGenre(context: self.context)
                        self.updateCachedGenre(cachedGenre, with: genre)
                    }
                    
                    try self.context.save()
                    promise(.success(()))
                } catch {
                    promise(.failure(AppError.dataError("Failed to save genres: \(error.localizedDescription)")))
                }
            }
        }
        .eraseToAnyPublisher()
    }
    
    func fetchCachedGenres() -> AnyPublisher<[Genre], Error> {
        Future<[Genre], Error> { [weak self] promise in
            guard let self = self else {
                promise(.failure(AppError.dataError("CachingManager deallocated")))
                return
            }
            
            self.context.perform {
                do {
                    let fetchRequest: NSFetchRequest<CachedGenre> = CachedGenre.fetchRequest()
                    fetchRequest.sortDescriptors = [NSSortDescriptor(key: "name", ascending: true)]
                    
                    let cachedGenres = try self.context.fetch(fetchRequest)
                    let genres = cachedGenres.map { self.convertToGenre($0) }
                    promise(.success(genres))
                } catch {
                    promise(.failure(AppError.dataError("Failed to fetch cached genres: \(error.localizedDescription)")))
                }
            }
        }
        .eraseToAnyPublisher()
    }
    
    func clearGenresCache() -> AnyPublisher<Void, Error> {
        Future<Void, Error> { [weak self] promise in
            guard let self = self else {
                promise(.failure(AppError.dataError("CachingManager deallocated")))
                return
            }
            
            self.context.perform {
                do {
                    let fetchRequest: NSFetchRequest<CachedGenre> = CachedGenre.fetchRequest()
                    let cachedGenres = try self.context.fetch(fetchRequest)
                    cachedGenres.forEach { self.context.delete($0) }
                    
                    try self.context.save()
                    promise(.success(()))
                } catch {
                    promise(.failure(AppError.dataError("Failed to clear genres cache: \(error.localizedDescription)")))
                }
            }
        }
        .eraseToAnyPublisher()
    }
    
    // MARK: - Movie Details Caching
    
    func saveMovieDetails(_ details: MovieDetails) -> AnyPublisher<Void, Error> {
        Future<Void, Error> { [weak self] promise in
            guard let self = self else {
                promise(.failure(AppError.dataError("CachingManager deallocated")))
                return
            }
            
            self.context.perform {
                do {
                    
                    // Check if movie details already exist
                    let fetchRequest: NSFetchRequest<CachedMovieDetails> = CachedMovieDetails.fetchRequest()
                    fetchRequest.predicate = NSPredicate(format: "id == %d", details.id)
                    
                    let existingDetails = try self.context.fetch(fetchRequest)
                    let cachedDetails: CachedMovieDetails
                    
                    if let existing = existingDetails.first {
                        cachedDetails = existing
                    } else {
                        cachedDetails = CachedMovieDetails(context: self.context)
                    }
                    
                    self.updateCachedMovieDetails(cachedDetails, with: details)
                    
                    try self.context.save()
                    promise(.success(()))
                } catch {
                    promise(.failure(AppError.dataError("Failed to save movie details: \(error.localizedDescription)")))
                }
            }
        }
        .eraseToAnyPublisher()
    }
    
    func fetchCachedMovieDetails(id: Int) -> AnyPublisher<MovieDetails?, Error> {
        Future<MovieDetails?, Error> { [weak self] promise in
            guard let self = self else {
                promise(.failure(AppError.dataError("CachingManager deallocated")))
                return
            }
            
            self.context.perform {
                do {
                    let fetchRequest: NSFetchRequest<CachedMovieDetails> = CachedMovieDetails.fetchRequest()
                    fetchRequest.predicate = NSPredicate(format: "id == %d", id)
                    
                    let cachedDetails = try self.context.fetch(fetchRequest)
                    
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
        }
        .eraseToAnyPublisher()
    }
    
    func clearMovieDetailsCache() -> AnyPublisher<Void, Error> {
        Future<Void, Error> { [weak self] promise in
            guard let self = self else {
                promise(.failure(AppError.dataError("CachingManager deallocated")))
                return
            }
            
            self.context.perform {
                do {
                    let fetchRequest: NSFetchRequest<CachedMovieDetails> = CachedMovieDetails.fetchRequest()
                    let cachedDetails = try self.context.fetch(fetchRequest)
                    cachedDetails.forEach { self.context.delete($0) }
                    
                    try self.context.save()
                    promise(.success(()))
                } catch {
                    promise(.failure(AppError.dataError("Failed to clear movie details cache: \(error.localizedDescription)")))
                }
            }
        }
        .eraseToAnyPublisher()
    }
    
    // MARK: - General Cache Management
    
    func clearAllCache() -> AnyPublisher<Void, Error> {
        Publishers.Zip3(
            clearMoviesCache(),
            clearGenresCache(),
            clearMovieDetailsCache()
        )
        .map { _, _, _ in () }
        .eraseToAnyPublisher()
    }
    
    func getCacheSize() -> AnyPublisher<String, Error> {
        Future<String, Error> { [weak self] promise in
            guard let self = self else {
                promise(.failure(AppError.dataError("CachingManager deallocated")))
                return
            }
            
            self.context.perform {
                do {
                    let moviesFetch: NSFetchRequest<CachedMovie> = CachedMovie.fetchRequest()
                    let moviesCount = try self.context.count(for: moviesFetch)
                    
                    let genresFetch: NSFetchRequest<CachedGenre> = CachedGenre.fetchRequest()
                    let genresCount = try self.context.count(for: genresFetch)
                    
                    let detailsFetch: NSFetchRequest<CachedMovieDetails> = CachedMovieDetails.fetchRequest()
                    let detailsCount = try self.context.count(for: detailsFetch)
                    
                    let sizeInfo = "Movies: \(moviesCount), Genres: \(genresCount), Details: \(detailsCount)"
                    promise(.success(sizeInfo))
                } catch {
                    promise(.failure(AppError.dataError("Failed to get cache size: \(error.localizedDescription)")))
                }
            }
        }
        .eraseToAnyPublisher()
    }
    
    // MARK: - Private Helper Methods
    
    private func updateCachedMovie(_ cached: CachedMovie, with movie: Movie) {
        cached.id = Int32(movie.id)
        cached.title = movie.title
        cached.posterPath = movie.posterPath
        cached.releaseDate = movie.releaseDate
        cached.overview = movie.overview
        cached.adult = movie.adult ?? false
        cached.backdropPath = movie.backdropPath
        cached.originalLanguage = movie.originalLanguage
        cached.originalTitle = movie.originalTitle
        cached.popularity = movie.popularity ?? 0.0
        cached.video = movie.video ?? false
        cached.voteAverage = movie.voteAverage ?? 0.0
        cached.voteCount = Int32(movie.voteCount ?? 0)
        
        // Convert genre IDs to comma-separated string
        if let genreIDs = movie.genreIDs, !genreIDs.isEmpty {
            cached.genreIds = genreIDs.map(String.init).joined(separator: ",")
        } else {
            cached.genreIds = nil
        }
    }
    
    private func convertToMovie(_ cached: CachedMovie) -> Movie {
        let genreIDs = cached.genreIds?.components(separatedBy: ",").compactMap { 
            let trimmed = $0.trimmingCharacters(in: .whitespaces)
            return trimmed.isEmpty ? nil : Int(trimmed)
        }
        
        return Movie(
            id: Int(cached.id),
            title: cached.title ?? "",
            posterPath: cached.posterPath,
            releaseDate: cached.releaseDate,
            overview: cached.overview,
            genreIDs: genreIDs,
            voteAverage: cached.voteAverage,
            voteCount: Int(cached.voteCount),
            popularity: cached.popularity,
            adult: cached.adult,
            backdropPath: cached.backdropPath,
            originalLanguage: cached.originalLanguage,
            originalTitle: cached.originalTitle,
            video: cached.video
        )
    }
    
    private func updateCachedGenre(_ cached: CachedGenre, with genre: Genre) {
        cached.id = Int32(genre.id)
        cached.name = genre.name
    }
    
    private func convertToGenre(_ cached: CachedGenre) -> Genre {
        return Genre(
            id: Int(cached.id),
            name: cached.name ?? ""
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
        cached.status = details.status
        cached.backdropPath = details.backdropPath
        cached.voteAverage = details.voteAverage ?? 0.0
        cached.voteCount = Int32(details.voteCount ?? 0)
        
        let languageNames = details.spokenLanguages?.map { $0.name } ?? []
        cached.spokenLanguages = languageNames.isEmpty ? nil : languageNames.joined(separator: ",")
        
        let genreIds = details.genres?.map { String($0.id) } ?? []
        cached.genreIds = genreIds.isEmpty ? nil : genreIds.joined(separator: ",")
    }
    
    private func convertToMovieDetails(_ cached: CachedMovieDetails) -> MovieDetails {
        let spokenLanguages: [SpokenLanguage] = cached.spokenLanguages?.components(separatedBy: ",").compactMap { 
            let trimmed = $0.trimmingCharacters(in: .whitespaces)
            return trimmed.isEmpty ? nil : SpokenLanguage(name: trimmed)
        } ?? []
        
        let genres: [Genre] = cached.genreIds?.components(separatedBy: ",").compactMap { genreIdString in
            let trimmed = genreIdString.trimmingCharacters(in: .whitespaces)
            guard !trimmed.isEmpty, let genreId = Int(trimmed) else { return nil }
            return Genre(id: genreId, name: getGenreName(for: genreId) ?? "")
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
            voteAverage: cached.voteAverage > 0 ? cached.voteAverage : nil,
            voteCount: Int(cached.voteCount)
        )
    }
    
    private func getGenreName(for genreId: Int) -> String? {
        let fetchRequest: NSFetchRequest<CachedGenre> = CachedGenre.fetchRequest()
        fetchRequest.predicate = NSPredicate(format: "id == %d", genreId)
        
        do {
            let cachedGenres = try context.fetch(fetchRequest)
            return cachedGenres.first?.name
        } catch {
            return nil
        }
    }
}
