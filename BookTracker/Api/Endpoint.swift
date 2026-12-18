//
//  Endpoint.swift
//  BookTracker
//
//  Created by Anna Alekseyevich on 17/12/2026.
//

import Foundation

struct Endpoint {
    let path: String
    var queryItems: [URLQueryItem] = []
    
    func url(baseURL: URL) throws -> URL {
        var components = URLComponents(
            url: baseURL.appending(path: path),
            resolvingAgainstBaseURL: false
        )
        
        if !queryItems.isEmpty {
            components?.queryItems = queryItems
        }
        guard let url = components?.url else { throw ApiError.invalidURL }
        return url
    }
}
