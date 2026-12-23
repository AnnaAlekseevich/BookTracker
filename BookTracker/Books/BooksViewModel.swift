//
//  BooksViewModel.swift
//  BookTracker
//
//  Created by Anna Alekseyevich on 16/10/2026.
//

import SwiftUI
import Observation

enum BooksRoute: Hashable {
    case wishList
    case bookDetails(book: Book)
}

@MainActor
@Observable
class BooksViewModel {
    private(set) var books: [Book] = []
    let storage: BooksWishListStorage
    var path: [BooksRoute] = []
    private let repository: BooksRepository
    private let pageSize = 20
    private let maxBooks = 1000
    private var searchID = 0
    private(set) var filters = BookFilters()
    private(set) var nextOffset = 0
    private(set) var state: BooksState = .idle
    var booksWishList: [Book] { storage.books }
    
    init(storage: BooksWishListStorage, repository: any BooksRepository = OpenLibraryBooksRepository()) {
        self.storage = storage
        self.repository = repository
    }

    //move to extension
    enum BooksState: Equatable {
        case idle
        case loading
        case loaded
        case loadingMore
        case loadMoreFailed
        case finished
        case error(String)
    }

    func applyFilters(_ filters: BookFilters) async {
        guard self.filters != filters else { return }
        self.filters = filters
        await loadBooks()
    }

    func loadBooks() async {
        searchID += 1
        books = []
        nextOffset = 0
        state = .loading
        await loadPage()
    }

    func loadMoreBooks() async {
        guard state == .loaded || state == .loadMoreFailed else { return }
        state = .loadingMore
        await loadPage()
    }

    private func loadPage() async {
        let currentSearch = searchID
        let isFirstPage = nextOffset == 0
        let limit = min(pageSize, maxBooks - nextOffset)

        do {
            try Task.checkCancellation()
            let page = try await repository.loadBooks(offset: nextOffset, limit: limit, filters: filters)
            try Task.checkCancellation()
            guard currentSearch == searchID else { return }
            appendPage(page)
        } catch {
            guard currentSearch == searchID else { return }
            if isCancellation(error) {
                state = isFirstPage ? .idle : .loaded
            } else {
                state = isFirstPage ? .error(error.localizedDescription) : .loadMoreFailed
            }
        }
    }

    private func isCancellation(_ error: Error) -> Bool {
        Task.isCancelled || error is CancellationError || (error as? URLError)?.code == .cancelled
    }

    private func appendPage(_ page: BooksPage) {
        let loadedIds = Set(books.map(\.id))
        let newBooks = page.books
            .filter { !loadedIds.contains($0.id) }

        books.append(contentsOf: newBooks)
        nextOffset += page.books.count
        let canLoadMore = !page.books.isEmpty && nextOffset < min(maxBooks, page.totalCount)

        state = canLoadMore ? .loaded : .finished
    }
    
    func isInWishList(_ book: Book) -> Bool {
        storage.contains(book: book)
    }
    
    func toggleWishList(_ book: Book) {
        storage.toggle(book: book)
    }
    
    func openBookDetails(_ book: Book) {
        path.append(.bookDetails(book: book))
    }
    
    func openBooksWishListScreen() {
        path.append(.wishList)
    }
}
