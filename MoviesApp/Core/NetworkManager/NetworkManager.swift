//
//  NetworkManager.swift
//  MoviesApp
//
//  Created by Paula Fayez on 04/08/2025.
//

import Foundation
import Combine

protocol NetworkManagerProtocol {
    func fetchData<T: Decodable>(from url: URL) -> AnyPublisher<T, Error>
}

final class NetworkManager: NetworkManagerProtocol {
    static let shared = NetworkManager()
    
    private let session: URLSession
    
    private init() {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 30.0
        config.timeoutIntervalForResource = 60.0
        config.waitsForConnectivity = true
        config.allowsCellularAccess = true
        config.allowsExpensiveNetworkAccess = true
        config.allowsConstrainedNetworkAccess = true
        
        self.session = URLSession(configuration: config)
    }
    
    func fetchData<T: Decodable>(from url: URL) -> AnyPublisher<T, Error> {
        var request = URLRequest(url: url)
        request.timeoutInterval = 30.0
        request.cachePolicy = .reloadIgnoringLocalCacheData

        let decoder = JSONDecoder()

        return session.dataTaskPublisher(for: request)
            .map(\.data)
            .decode(type: T.self, decoder: decoder)
            .retry(1)
            .mapError { error in
                if let decodingError = error as? DecodingError {
                    return AppError.decodingError("The data couldn't be read because it isn't in the correct format.")
                } else if (error as NSError).code == NSURLErrorCancelled {
                    return AppError.networkError("Request was cancelled")
                } else if (error as NSError).domain == NSURLErrorDomain {
                    return AppError.networkError("Network error: \(error.localizedDescription)")
                } else {
                    return AppError.networkError(error.localizedDescription)
                }
            }
            .eraseToAnyPublisher()
    }

}
