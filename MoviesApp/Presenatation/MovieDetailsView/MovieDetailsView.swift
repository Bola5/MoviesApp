//
//  MovieDetailsView.swift
//  MoviesApp
//
//  Created by Paula Fayez on 04/08/2025.
//

import SwiftUI

struct MovieDetailsView: View {
    let movie: Movie
    @StateObject var viewModel: MovieDetailsViewModel
    @Environment(\.movieRouter) private var router
    
    init(movie: Movie, viewModel: MovieDetailsViewModel) {
        self.movie = movie
        self._viewModel = StateObject(wrappedValue: viewModel)
    }
    
    var body: some View {
        Group {
            if viewModel.isLoading {
                ProgressView("Loading movie details...")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if let movieDetails = viewModel.movieDetails {
                movieDetailsContent(movie: movieDetails)
            } else if let errorMessage = viewModel.errorMessage {
                ErrorView(message: errorMessage) {
                    viewModel.refreshData()
                }
            } else {
                EmptyStateView()
            }
        }
        .navigationTitle("Movie Details")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button("Back") {
                    router.navigateBack()
                }
            }
            
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Refresh") {
                    viewModel.refreshData()
                }
                .disabled(viewModel.isLoading)
            }
        }
        .onAppear {
            viewModel.loadMovieDetails()
        }
    }
    
    @ViewBuilder
    private func movieDetailsContent(movie: MovieDetails) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Header with poster and title
                movieHeader(movie: movie)
                
                // Movie info sections
                VStack(alignment: .leading, spacing: 16) {
                    movieBasicInfo(movie: movie)
                    movieFinancialInfo(movie: movie)
                    movieAdditionalInfo(movie: movie)
                }
                .padding(.horizontal)
            }
        }
    }
    
    private func movieHeader(movie: MovieDetails) -> some View {
        VStack(spacing: 16) {
            // Backdrop Image
            if let backdropURL = movie.backdropURL {
                AsyncImage(url: backdropURL) { image in
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                } placeholder: {
                    Rectangle()
                        .fill(Color.gray.opacity(0.3))
                }
                .frame(height: 200)
                .clipped()
            }
            
            HStack(alignment: .top, spacing: 16) {
                // Poster Image
                AsyncImage(url: movie.posterURL) { image in
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                } placeholder: {
                    Rectangle()
                        .fill(Color.gray.opacity(0.3))
                        .overlay(
                            Image(systemName: "film")
                                .foregroundColor(.gray)
                        )
                }
                .frame(width: 120, height: 180)
                .cornerRadius(12)
                .shadow(radius: 5)
                
                // Title and Year
                VStack(alignment: .leading, spacing: 8) {
                    Text(movie.title)
                        .font(.title2)
                        .fontWeight(.bold)
                        .multilineTextAlignment(.leading)
                    
                    Text(movie.releaseYearMonth)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    
                    // Rating
                    if let voteAverage = movie.voteAverage {
                        HStack {
                            Image(systemName: "star.fill")
                                .foregroundColor(.yellow)
                            Text(String(format: "%.1f", voteAverage))
                                .font(.subheadline)
                                .fontWeight(.semibold)
                        }
                    }
                    
                    Spacer()
                }
                
                Spacer()
            }
            .padding(.horizontal)
        }
    }
    
    private func movieBasicInfo(movie: MovieDetails) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            // Overview
            SectionHeader(title: "Overview")
            Text(movie.overview ?? "No overview available")
                .font(.body)
                .fixedSize(horizontal: false, vertical: true)
            
            // Genres
            if let genres = movie.genres, !genres.isEmpty {
                SectionHeader(title: "Genres")
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(genres) { genre in
                            Text(genre.name)
                                .font(.caption)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(Color.blue)
                                .foregroundColor(.white)
                                .cornerRadius(16)
                        }
                    }
                    .padding(.horizontal, 1)
                }
            }
            
            // Status and Runtime
            if let status = movie.status {
                DetailRow(title: "Status", value: status)
            }
            
            if let runtime = movie.runtime, runtime > 0 {
                DetailRow(title: "Runtime", value: movie.formattedRuntime)
            }
        }
    }
    
    private func movieFinancialInfo(movie: MovieDetails) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            if let budget = movie.budget, budget > 0 {
                DetailRow(title: "Budget", value: movie.formattedBudget)
            }
            
            if let revenue = movie.revenue, revenue > 0 {
                DetailRow(title: "Revenue", value: movie.formattedRevenue)
            }
        }
    }
    
    private func movieAdditionalInfo(movie: MovieDetails) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            // Spoken Languages
            if !movie.spokenLanguageNames.isEmpty {
                DetailRow(title: "Spoken Languages", value: movie.spokenLanguageNames.joined(separator: ", "))
            }
            
            // Homepage
            if let homepage = movie.homepage, !homepage.isEmpty, let url = URL(string: homepage) {
                HStack {
                    Text("Homepage:")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(.secondary)
                    
                    Link("Visit Website", destination: url)
                        .font(.subheadline)
                }
            }
        }
    }
}

// MARK: - Supporting Views

struct SectionHeader: View {
    let title: String
    
    var body: some View {
        Text(title)
            .font(.headline)
            .fontWeight(.semibold)
            .padding(.top, 8)
    }
}

struct DetailRow: View {
    let title: String
    let value: String
    
    var body: some View {
        HStack(alignment: .top) {
            Text("\(title):")
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundColor(.secondary)
                .frame(width: 100, alignment: .leading)
            
            Text(value)
                .font(.subheadline)
                .multilineTextAlignment(.leading)
            
            Spacer()
        }
    }
}
