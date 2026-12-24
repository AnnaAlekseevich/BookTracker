//
//  BooksRepository.swift
//  BookTracker
//
//  Created by Anna Alekseyevich on 18/12/2026.
//

import Foundation

struct BooksPage {
    let books: [Book]
    let totalCount: Int
}

protocol BooksRepository {
    func loadBooks(offset: Int, limit: Int, filters: BookFilters) async throws -> BooksPage
    func loadBookDetails(id: String) async throws -> BookDetails
}
