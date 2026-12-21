//
//  Copyright (C) 2019 Dmytro Lisitsyn
//
//  Permission is hereby granted, free of charge, to any person obtaining a copy
//  of this software and associated documentation files (the "Software"), to deal
//  in the Software without restriction, including without limitation the rights
//  to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
//  copies of the Software, and to permit persons to whom the Software is
//  furnished to do so, subject to the following conditions:
//
//  The above copyright notice and this permission notice shall be included in all
//  copies or substantial portions of the Software.
//
//  THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
//  IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
//  FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
//  AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
//  LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
//  OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
//  SOFTWARE.
//

import Foundation

public protocol NetworkSession {
    func data(for request: URLRequest) async throws -> (Data, URLResponse)
    func data<T: NetworkRequest>(for request: T, in context: NetworkContext) async throws -> T.NetworkSuccess
}

extension NetworkSession {

    public func data<T: NetworkRequest>(for request: T, in context: NetworkContext) async throws -> T.NetworkSuccess {
        var components = NetworkRequestComponents()
        request.prepareRequest(&components, in: context)

        let urlRequest = components.makeURLRequest(in: context)
        let (data, response) = try await data(for: urlRequest)

        if let response = response as? HTTPURLResponse, response.statusCode >= 400 {
            let error = try T.NetworkFailure(networkBody: data, statusCode: response.statusCode)
            throw error as Error
        } else {
            let success = try T.NetworkSuccess(networkBody: data)
            return success
        }
    }

}

// - MARK: URLSession

extension URLSession: NetworkSession {
    
}
