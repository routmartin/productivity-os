import Foundation
@testable import ProductivityOS

/// Mock transport for service-level tests. Records requests and returns
/// scripted results without touching the network.
///
/// View models and services issue concurrent requests, so all mutable state
/// is guarded by a lock to prevent data races on the recorded request array
/// and the scripted response queues.
public final class MockAPIClient: APIRequesting, @unchecked Sendable {
    public struct Recorded: Sendable {
        public let method: String
        public let path: String
        public let queryItems: [URLQueryItem]?
        public let body: Data?
    }

    private let lock = NSLock()
    private var _recordedRequests: [Recorded] = []
    private var _responsesByPath: [String: Result<(Data, Int), Error>] = [:]
    private var _scriptedResponses: [Result<(Data, Int), Error>] = []
    private var _defaultResponse: Result<(Data, Int), Error> = .success((Data("[]".utf8), 200))

    public var recordedRequests: [Recorded] {
        lock.withLock { _recordedRequests }
    }

    /// Responses mapped by endpoint path, useful for concurrent fetches to different endpoints.
    public var responsesByPath: [String: Result<(Data, Int), Error>] {
        get { lock.withLock { _responsesByPath } }
        set { lock.withLock { _responsesByPath = newValue } }
    }

    /// Scripted responses consumed in order (one per request).
    public var scriptedResponses: [Result<(Data, Int), Error>] {
        get { lock.withLock { _scriptedResponses } }
        set { lock.withLock { _scriptedResponses = newValue } }
    }

    public var defaultResponse: Result<(Data, Int), Error> {
        get { lock.withLock { _defaultResponse } }
        set { lock.withLock { _defaultResponse = newValue } }
    }

    public init() {}

    public func request<T: Decodable>(_ endpoint: Endpoint) async throws -> T {
        let (data, _) = try await send(endpoint)
        do {
            return try APIClient.jsonDecoder.decode(T.self, from: data)
        } catch {
            throw APIError.decodingError(error.localizedDescription)
        }
    }

    public func send(_ endpoint: Endpoint) async throws -> (Data, HTTPURLResponse) {
        let outcome: Result<(Data, Int), Error> = lock.withLock {
            _recordedRequests.append(
                Recorded(
                    method: endpoint.method.rawValue,
                    path: endpoint.path,
                    queryItems: endpoint.queryItems,
                    body: endpoint.body
                )
            )

            if let pathOutcome = _responsesByPath[endpoint.path] {
                return pathOutcome
            } else if !_scriptedResponses.isEmpty {
                return _scriptedResponses.removeFirst()
            } else {
                return _defaultResponse
            }
        }

        switch outcome {
        case .success(let (data, status)):
            let response = HTTPURLResponse(
                url: URL(string: "https://test.local\(endpoint.path)")!,
                statusCode: status,
                httpVersion: "HTTP/1.1",
                headerFields: nil
            )!
            return (data, response)
        case .failure(let error):
            throw error
        }
    }
}
