//
//  Extensions.swift
//  MoviesApp
//
//  Created by Paula Fayez on 04/08/2025.
//

import SwiftUI

extension EnvironmentValues {
    var movieRouter: MovieRouter {
        get { self[MovieRouterKey.self] }
        set { self[MovieRouterKey.self] = newValue }
    }
}
