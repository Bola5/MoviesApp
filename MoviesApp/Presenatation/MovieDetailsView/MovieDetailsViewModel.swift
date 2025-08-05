//
//  MovieDetailsViewModel.swift
//  MoviesApp
//
//  Created by Paula Fayez on 04/08/2025.
//

import Foundation
import Combine
import SwiftUI

@MainActor
final class MovieDetailsViewModel: ObservableObject {
    // MARK: - Published Properties
    @Published var movieDetails: MovieDetails?
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    
    // MARK: - Private Properties
    private let useCase: MovieDetailsUseCaseProtocol
    private var cancellables = Set<AnyCancellable>()
    private let movie: Movie
    
    // MARK: - Initialization
    init(movie: Movie, useCase: MovieDetailsUseCaseProtocol) {
        self.movie = movie
        self.useCase = useCase
    }
    
    // MARK: - Public Methods
    func loadMovieDetails() {
        fetchMovieDetails()
    }
    
    func refreshData() {
        fetchMovieDetails(forceRefresh: true)
    }
    
    // MARK: - Private Methods
    
    private func fetchMovieDetails(forceRefresh: Bool = false) {
        isLoading = true
        errorMessage = nil
        
        useCase.fetchMovieDetails(id: movie.id, forceRefresh: forceRefresh)
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { [weak self] completion in
                    self?.isLoading = false
                    
                    if case .failure(let error) = completion {
                        self?.errorMessage = error.localizedDescription
                    }
                },
                receiveValue: { [weak self] details in
                    self?.movieDetails = details
                }
            )
            .store(in: &cancellables)
    }
}