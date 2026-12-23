//
//  OpenLibraryEndpoints.swift
//  BookTracker
//
//  Created by Anna Alekseyevich on 18/12/2026.
//

import Foundation

extension Endpoint {
    static func searchBooks(offset: Int, limit: Int, year: Int) -> Endpoint {
        Endpoint(
            path: "search.json",
            queryItems: [
                .init(name: "q", value: "subject:fiction language:eng first_publish_year:[\(year - 1) TO \(year)]"),
                .init(name: "sort", value: "new"),
                .init(name: "offset", value: "\(offset)"),
                .init(name: "limit", value: "\(limit)"),
                .init(name: "fields", value: "key,title,author_name,cover_i,first_publish_year"),
            ]
        )
    }

    static func bookDetails(id: String) -> Endpoint {
        Endpoint(path: "\(id).json")
    }
}
