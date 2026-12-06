//
//  BooksWishListStorage.swift
//  BookTracker
//
//  Created by Anna Alekseyevich on 20/11/2026.
//

import Observation
import Foundation
import SwiftData

@Observable
class BooksWishListStorage {
    private(set) var books: [Book] = []
    
    @ObservationIgnored
    private let context: ModelContext
    
    init(context: ModelContext) {
        self.context = context
        reload()
    }
    
    func toggle(book: Book) {
        if contains(book: book) {
            removeBook(book: book)
        } else {
            addBook(book: book)
        }
    }
}

extension BooksWishListStorage {
    
    func removeBook(book: Book) {
        deleteBook(ids: [book.id])
    }
    
    func contains(book: Book) -> Bool {
        books.contains { $0.id == book.id }
    }
}

// MARK: DATABASE

extension BooksWishListStorage {
    
    func fetchBooks() throws -> [WishListBook] {
        try context.fetch(FetchDescriptor<WishListBook>(
            sortBy: [SortDescriptor(\.addedAt), SortDescriptor(\.bookId)]
        ))
    }
    
    func reload() {
        do {
            books = try fetchBooks().map(\.book)
        } catch {
            print("Books can't be loaded")
        }
    }
    
    func performChange(change: () throws -> Void) -> Bool {
        do {
            try change()
            try context.save()
        } catch {
            context.rollback()
            return false
        }
        reload()
        return true
    }
    
    @discardableResult
    func addBook(book: Book) -> Bool {
        performChange {
            let books = try fetchBooks()
            guard !books.contains(where: { $0.bookId == book.id }) else { return }
            
            context.insert(WishListBook(book: book))
        }
    }
    
    @discardableResult
    func deleteBook(ids: Set<String>) -> Bool {
        performChange {
            for book in try fetchBooks() where ids.contains(book.bookId) { context.delete(book) }
        }
    }
}
