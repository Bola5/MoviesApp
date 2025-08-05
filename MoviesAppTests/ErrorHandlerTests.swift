//
//  ErrorHandlerTests.swift
//  MoviesAppTests
//
//  Created by Paula Fayez on 04/08/2025.
//

import XCTest
@testable import MoviesApp

final class ErrorHandlerTests: XCTestCase {
    
    func testAppErrorNetworkError() {
        // Given
        let error = AppError.networkError("Network connection failed")
        
        // When
        let localizedDescription = error.localizedDescription
        
        // Then
        XCTAssertEqual(localizedDescription, "Network Error: Network connection failed")
    }
    
    func testAppErrorDecodingError() {
        // Given
        let error = AppError.decodingError("Invalid JSON format")
        
        // When
        let localizedDescription = error.localizedDescription
        
        // Then
        XCTAssertEqual(localizedDescription, "Data Error: Invalid JSON format")
    }
    
    func testAppErrorDataError() {
        // Given
        let error = AppError.dataError("Database error")
        
        // When
        let localizedDescription = error.localizedDescription
        
        // Then
        XCTAssertEqual(localizedDescription, "Data Error: Database error")
    }
    
    func testAppErrorCases() {
        // Test all error cases
        let networkError = AppError.networkError("Network error")
        let decodingError = AppError.decodingError("Decoding error")
        let dataError = AppError.dataError("Data error")
        
        // Then
        XCTAssertNotNil(networkError)
        XCTAssertNotNil(decodingError)
        XCTAssertNotNil(dataError)
        
        XCTAssertEqual(networkError.localizedDescription, "Network Error: Network error")
        XCTAssertEqual(decodingError.localizedDescription, "Data Error: Decoding error")
        XCTAssertEqual(dataError.localizedDescription, "Data Error: Data error")
    }
    
    func testAppErrorEquality() {
        // Given
        let error1 = AppError.networkError("Test error")
        let error2 = AppError.networkError("Test error")
        let error3 = AppError.decodingError("Test error")
        
        // Then
        XCTAssertEqual(error1, error2)
        XCTAssertNotEqual(error1, error3)
    }
    
    func testAppErrorHashable() {
        // Given
        let error1 = AppError.networkError("Test error")
        let error2 = AppError.decodingError("Test error")
        let error3 = AppError.networkError("Test error")
        
        // When
        let set: Set<AppError> = [error1, error2, error3]
        
        // Then
        XCTAssertEqual(set.count, 2) // error1 and error3 are equal, error2 is different
    }
} 