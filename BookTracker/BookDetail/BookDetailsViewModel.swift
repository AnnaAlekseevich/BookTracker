//
//  BookDetailsViewModel.swift
//  BookTracker
//
//  Created by Anna Alekseyevich on 08/11/2026.
//

import SwiftUI
import Observation

@Observable
class BookDetailsViewModel {
    private let storage: BooksWishListStorage
    let book: Book
    private(set) var state: BookState = .loading
    private let api = BooksApi()
    
    var isInWishList: Bool {
        storage.contains(book: book)
    }
    
    init(book: Book, storage: BooksWishListStorage) {
        self.book = book
        self.storage = storage
    }
    
    enum BookState: Equatable {
        case loading
        case loaded(BookDetails) 
        case error(String)
    }
    
    func loadBook() async {
        state = .loading

        do {
            let details = try await api.loadBook(id: book.id).makeBookDetails()
            print("details -> \(details)")
            state = .loaded(details)
        } catch {
            print("Loading error: \(error)")
            state = .error(error.localizedDescription)
        }
    }
    
    func toggleWishList() {
        storage.toggle(book: book)
    }
}
