//
//  OpenLibraryEndpoints.swift
//  BookTracker
//
//  Created by Anna Alekseyevich on 18/12/2026.
//

import Foundation

extension Endpoint {
    static func searchBooks(offset: Int, limit: Int, filters: BookFilters) -> Endpoint {
        var terms = ["first_publish_year:[\(filters.earliestYear) TO \(BookFilters.currentYear)]"]
        if filters.subject != .any {
            terms.append("subject:\(filters.subject.rawValue)")
        }
        if filters.language != .any {
            terms.append("language:\(filters.language.rawValue)")
        }
        if filters.onlyFreeEbooks {
            terms.append("ebook_access:public")
        }

        return Endpoint(
            path: "search.json",
            queryItems: [
                .init(name: "q", value: terms.joined(separator: " ")),
                .init(name: "sort", value: filters.sort.rawValue),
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
