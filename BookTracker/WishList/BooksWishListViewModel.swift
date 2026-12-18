//
//  BooksWishListViewModel.swift
//  BookTracker
//
//  Created by Anna Alekseyevich on 22/10/2026.
//

import Foundation
import Observation

enum BooksWishListState {
    case empty
    case filled
}

@Observable
final class BooksWishListViewModel {
    let storage: BooksWishListStorage
    var books: [Book] { storage.books }
    var selectedBook: Book?
    let repository: BooksRepository
    
    init(storage: BooksWishListStorage, repository: BooksRepository) {
        self.storage = storage
        self.repository = repository
    }

    var state: BooksWishListState {
        if books.isEmpty { .empty } else { .filled }
    }

    func deleteBook(index: IndexSet) {
//        if let firstIndex = index.first {  }
        let ids = Set(index.map { books[$0].id })
        storage.deleteBook(ids: ids)
    }
    
    func toggleWishList(_ book: Book) {
        storage.toggle(book: book)
    }
    
    func openBookDetails(_ book: Book) {
        selectedBook = book
    }
}
