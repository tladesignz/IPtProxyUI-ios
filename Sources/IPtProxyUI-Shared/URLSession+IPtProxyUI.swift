//
//  URLSession+IPtProxyUI.swift
//  IPtProxyUI
//
//  Created by Benjamin Erhart on 2021-11-29.
//  Copyright © 2019 - 2026 Guardian Project. All rights reserved.
//

import Foundation

public extension URLSession {

    func api<T: Codable>(for request: URLRequest) async throws -> T {
        let (data, response) = try await self.data(for: request)

//        print("[\(String(describing: type(of: self)))]#api data=\(String(describing: String(data: data, encoding: .utf8))), response=\(String(describing: response)))")

        guard let response = response as? HTTPURLResponse else {
            throw ApiError.noHttpResponse
        }

        guard response.statusCode == 200 else {
            throw ApiError.no200Status(response: response, body: data)
        }

        guard !data.isEmpty else {
            throw ApiError.noBody
        }

        if let error = (try? MoatApi.decoder.decode(MoatApi.Errors.self, from: data))?.errors.first {
            throw error
        }

        if String(describing: T.self) == "Data" {
            return data as! T
        }

        return try MoatApi.decoder.decode(T.self, from: data)
    }
}
