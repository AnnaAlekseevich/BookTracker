//
//  BookDetails.swift
//  BookTracker
//
//  Created by Anna Alekseyevich on 07/12/2026.
//

import Foundation

struct BookDetails: Equatable {
    let id: String
    let title: String
    let description: String?
    let coverURL: URL?
    let subjects: [String]
    let firstPublishDate: String?
    let authorKeys: [String]
}

extension BookDetailsDTO {
    func makeBookDetails() -> BookDetails {
        let coverURL = covers?
            .first { $0 > 0 }        
            .flatMap { URL(string: "https://covers.openlibrary.org/b/id/\($0)-L.jpg?default=false") }

        return BookDetails(
            id: key,
            title: title,
            description: description?.value,
            coverURL: coverURL,
            subjects: subjects ?? [],
            firstPublishDate: firstPublishDate,
            authorKeys: authors?.map(\.author.key) ?? []
        )
    }
}
