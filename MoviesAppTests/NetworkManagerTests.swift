//
//  NetworkManagerTests.swift
//  MoviesAppTests
//
//  Created by Paula Fayez on 04/08/2025.
//

import XCTest
import Combine
@testable import MoviesApp

// MARK: - Test Response Model
private struct TestResponse: Codable {
    let slideshow: Slideshow?
    
    struct Slideshow: Codable {
        let author: String?
        let date: String?
        let slides: [Slide]?
        let title: String?
        
        struct Slide: Codable {
            let title: String?
            let type: String?
            let items: [String]?
        }
    }
}

final class NetworkManagerTests: XCTestCase {
    private var networkManager: NetworkManager!
    private var cancellables: Set<AnyCancellable>!
    
    override func setUp() {
        super.setUp()
        networkManager = NetworkManager.shared
        cancellables = Set<AnyCancellable>()
    }
    
    override func tearDown() {
        cancellables = nil
        networkManager = nil
        super.tearDown()
    }
    
    func testFetchDataSuccess() {
        // Given
        let expectation = XCTestExpectation(description: "Network request completes")
        let url = URL(string: "https://httpbin.org/json")!
        
        // When
        networkManager.fetchData(from: url)
            .sink(
                receiveCompletion: { completion in
                    if case .failure = completion {
                        XCTFail("Expected success")
                    }
                    expectation.fulfill()
                },
                receiveValue: { (data: TestResponse) in
                    // Then
                    XCTAssertNotNil(data)
                }
            )
            .store(in: &cancellables)
        
        wait(for: [expectation], timeout: 10.0)
    }
    
    func testFetchDataInvalidURL() {
        // Given
        let expectation = XCTestExpectation(description: "Network request fails")
        let url = URL(string: "invalid-url")!
        
        // When
        networkManager.fetchData(from: url)
            .sink(
                receiveCompletion: { completion in
                    if case .failure = completion {
                        expectation.fulfill()
                    } else {
                        XCTFail("Expected failure")
                    }
                },
                receiveValue: { (data: TestResponse) in
                    XCTFail("Expected failure")
                }
            )
            .store(in: &cancellables)
        
        wait(for: [expectation], timeout: 10.0)
    }
}