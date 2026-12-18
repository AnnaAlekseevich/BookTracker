//
//  OpenLibraryBooksRepository.swift
//  BookTracker
//
//  Created by Anna Alekseyevich on 18/12/2026.
//

import Foundation

struct OpenLibraryBooksRepository: BooksRepository {
    private let client: APIClient

    init(client: APIClient = URLSessionAPIClient(baseURL: URL(string: "https://openlibrary.org")!)) {
            self.client = client
        }

    func loadBooks(offset: Int, limit: Int) async throws -> BooksPage {
        let year = Calendar.current.component(.year, from: .now)
        let response: BooksResponse = try await client.get(
            .searchBooks(offset: offset, limit: limit, year: year)
        )
        return BooksPage(
            books: response.docs.map { $0.makeBook() },
            totalCount: response.numFound
        )
    }

    func loadBookDetails(id: String) async throws -> BookDetails {
        let dto: BookDetailsDTO = try await client.get(.bookDetails(id: id))
        return dto.makeBookDetails()
    }
}
