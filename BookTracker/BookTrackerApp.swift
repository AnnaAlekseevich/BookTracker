//
//  BookTrackerApp.swift
//  BookTracker
//
//  Created by Anna Alekseyevich on 05/10/2026.
//

import SwiftUI
import SwiftData

@main
struct BookTrackerApp: App {
    @State
    private var storage: BooksWishListStorage
    
    private let container: ModelContainer
    private let repository: BooksRepository = OpenLibraryBooksRepository()
    
    init() {
        do {
            let container = try ModelContainer(for: WishListBook.self)
            self.container = container
            
            _storage = State(initialValue: BooksWishListStorage(context: container.mainContext))
        } catch {
            fatalError("Can't load DataBase")
        }
    }
    
    var body: some Scene {
        WindowGroup {
            RootView(storage: storage, repository: repository)
        }
        .modelContainer(container)
    }
}
