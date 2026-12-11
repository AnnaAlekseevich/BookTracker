//
//  WishListBook.swift
//  BookTracker
//
//  Created by Anna Alekseyevich on 27/11/2026.
//

import Foundation
import SwiftData

@Model
class WishListBook {
    @Attribute(.unique)
    var bookId: String
    var title: String
    var bookDescription: String
    var coverUrl: URL?
    var addedAt: Date
    
    init(book: Book, addedAt: Date = .now) {
        bookId = book.id
        title = book.title
        bookDescription = book.description
        coverUrl = book.coverURL
        self.addedAt = addedAt
    }
    
    var book: Book {
        Book(id: bookId, title: title, description: bookDescription, coverURL: coverUrl)
    }
    
}
