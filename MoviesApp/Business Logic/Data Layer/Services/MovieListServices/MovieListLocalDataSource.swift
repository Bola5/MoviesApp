//
//  MovieListLocalDataSource.swift
//  MoviesApp
//
//  Created by Paula Fayez on 04/08/2025.
//

import Foundation
import CoreData
import Combine

protocol MovieListLocalDataSourceProtocol {
    func fetchCachedMovies() -> AnyPublisher<[Movie], Error>
    func fetchCachedGenres() -> AnyPublisher<[Genre], Error>
    func saveMovies(_ movies: [Movie], for page: Int) -> AnyPublisher<Void, Error>
    func saveGenres(_ genres: [Genre]) -> AnyPublisher<Void, Error>
    func clearCache() -> AnyPublisher<Void, Error>
}

final class MovieListLocalDataSource: MovieListLocalDataSourceProtocol {
    private let persistentContainer: NSPersistentContainer
    
    init(persistentContainer: NSPersistentContainer = PersistenceController.shared.container) {
        self.persistentContainer = persistentContainer
    }
    
    func fetchCachedMovies() -> AnyPublisher<[Movie], Error> {
        return Future<[Movie], Error> { [weak self] promise in
            guard let self = self else {
                promise(.failure(AppError.dataError("LocalDataSource deallocated")))
                return
            }
            
            let context = self.persistentContainer.viewContext
            let request: NSFetchRequest<CachedMovie> = CachedMovie.fetchRequest()
            request.sortDescriptors = [NSSortDescriptor(keyPath: \CachedMovie.id, ascending: true)]
            
            do {
                let cachedMovies = try context.fetch(request)
                let movies = cachedMovies.compactMap { self.convertToMovie($0) }
                promise(.success(movies))
            } catch {
                promise(.failure(AppError.dataError("Failed to fetch cached movies: \(error.localizedDescription)")))
            }
        }
        .eraseToAnyPublisher()
    }
    
    func fetchCachedGenres() -> AnyPublisher<[Genre], Error> {
        return Future<[Genre], Error> { [weak self] promise in
            guard let self = self else {
                promise(.failure(AppError.dataError("LocalDataSource deallocated")))
                return
            }
            
            let context = self.persistentContainer.viewContext
            let request: NSFetchRequest<CachedGenre> = CachedGenre.fetchRequest()
            request.sortDescriptors = [NSSortDescriptor(keyPath: \CachedGenre.id, ascending: true)]
            
            do {
                let cachedGenres = try context.fetch(request)
                let genres = cachedGenres.compactMap { self.convertToGenre($0) }
                promise(.success(genres))
            } catch {
                promise(.failure(AppError.dataError("Failed to fetch cached genres: \(error.localizedDescription)")))
            }
        }
        .eraseToAnyPublisher()
    }
    
    func saveMovies(_ movies: [Movie], for page: Int) -> AnyPublisher<Void, Error> {
        return Future<Void, Error> { [weak self] promise in
            guard let self = self else {
                promise(.failure(AppError.dataError("LocalDataSource deallocated")))
                return
            }
            
            let context = self.persistentContainer.newBackgroundContext()
            
            context.perform {
                do {
                    // Only clear existing data if this is page 1 (fresh load)
                    if page == 1 {
                        let deleteRequest = NSBatchDeleteRequest(fetchRequest: CachedMovie.fetchRequest())
                        try context.execute(deleteRequest)
                    }
                    
                    for movie in movies {
                        self.saveMovie(movie, in: context)
                    }
                    
                    try context.save()
                    promise(.success(()))
                } catch {
                    promise(.failure(AppError.dataError("Failed to save movies: \(error.localizedDescription)")))
                }
            }
        }
        .eraseToAnyPublisher()
    }
    
    func saveGenres(_ genres: [Genre]) -> AnyPublisher<Void, Error> {
        return Future<Void, Error> { [weak self] promise in
            guard let self = self else {
                promise(.failure(AppError.dataError("LocalDataSource deallocated")))
                return
            }
            
            let context = self.persistentContainer.newBackgroundContext()
            
            context.perform {
                do {
                    // Clear existing genres
                    let deleteRequest = NSBatchDeleteRequest(fetchRequest: CachedGenre.fetchRequest())
                    try context.execute(deleteRequest)
                    
                    for genre in genres {
                        self.saveGenre(genre, in: context)
                    }
                    
                    try context.save()
                    promise(.success(()))
                } catch {
                    promise(.failure(AppError.dataError("Failed to save genres: \(error.localizedDescription)")))
                }
            }
        }
        .eraseToAnyPublisher()
    }
    
    func clearCache() -> AnyPublisher<Void, Error> {
        return Future<Void, Error> { [weak self] promise in
            guard let self = self else {
                promise(.failure(AppError.dataError("LocalDataSource deallocated")))
                return
            }
            
            let context = self.persistentContainer.newBackgroundContext()
            
            context.perform {
                do {
                    let movieDeleteRequest = NSBatchDeleteRequest(fetchRequest: CachedMovie.fetchRequest())
                    try context.execute(movieDeleteRequest)
                    
                    let genreDeleteRequest = NSBatchDeleteRequest(fetchRequest: CachedGenre.fetchRequest())
                    try context.execute(genreDeleteRequest)
                    
                    try context.save()
                    promise(.success(()))
                } catch {
                    promise(.failure(AppError.dataError("Failed to clear cache: \(error.localizedDescription)")))
                }
            }
        }
        .eraseToAnyPublisher()
    }
    
    // MARK: - Private Helper Methods
    
    private func convertToMovie(_ cachedMovie: CachedMovie) -> Movie? {
        let genreIDs = cachedMovie.genreIds?.components(separatedBy: ",").compactMap { Int($0.trimmingCharacters(in: .whitespaces)) } ?? []
        
        return Movie(
            id: Int(cachedMovie.id),
            title: cachedMovie.title ?? "",
            posterPath: cachedMovie.posterPath,
            releaseDate: cachedMovie.releaseDate,
            overview: cachedMovie.overview,
            genreIDs: genreIDs,
            voteAverage: cachedMovie.voteAverage,
            voteCount: Int(cachedMovie.voteCount),
            popularity: cachedMovie.popularity,
            adult: cachedMovie.adult,
            backdropPath: cachedMovie.backdropPath,
            originalLanguage: cachedMovie.originalLanguage,
            originalTitle: cachedMovie.originalTitle,
            video: cachedMovie.video
        )
    }
    
    private func convertToGenre(_ cachedGenre: CachedGenre) -> Genre? {
        return Genre(
            id: Int(cachedGenre.id),
            name: cachedGenre.name ?? ""
        )
    }
    
    private func saveMovie(_ movie: Movie, in context: NSManagedObjectContext) {
        let cachedMovie = CachedMovie(context: context)
        cachedMovie.id = Int32(movie.id)
        cachedMovie.title = movie.title
        cachedMovie.posterPath = movie.posterPath
        cachedMovie.releaseDate = movie.releaseDate
        cachedMovie.overview = movie.overview
        cachedMovie.genreIds = movie.genreIDs?.map { String($0) }.joined(separator: ",")
        cachedMovie.voteAverage = movie.voteAverage ?? 0.0
        cachedMovie.voteCount = Int32(movie.voteCount ?? 0)
        cachedMovie.popularity = movie.popularity ?? 0.0
        cachedMovie.adult = movie.adult ?? false
        cachedMovie.backdropPath = movie.backdropPath
        cachedMovie.originalLanguage = movie.originalLanguage
        cachedMovie.originalTitle = movie.originalTitle
        cachedMovie.video = movie.video ?? false
    }
    
    private func saveGenre(_ genre: Genre, in context: NSManagedObjectContext) {
        let cachedGenre = CachedGenre(context: context)
        cachedGenre.id = Int32(genre.id)
        cachedGenre.name = genre.name
    }
}