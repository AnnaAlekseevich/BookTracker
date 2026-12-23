//
//  BooksView.swift
//  BookTracker
//
//  Created by Anna Alekseyevich on 23/10/2026.
//

import SwiftUI

struct BooksView: View {
    @State private var model: BooksViewModel
    @State private var isShowingFilters = false
    
    init(storage: BooksWishListStorage) {
        _model = State(initialValue: BooksViewModel(storage: storage))
    }
    
    var body: some View {
        NavigationStack(path: $model.path) {
            Group {
                switch model.state {
                case .idle:
                    Button("Load books") {
                        Task { await model.loadBooks() }
                    }

                case .loading:
                    ProgressView()
                
                case .error(let message):
                    ContentUnavailableView {
                        Label(
                            "Couldn't load books",
                            systemImage: "wifi.exclamationmark"
                        )
                    } description: {
                        Text(message)
                    } actions: {
                        Button("Try again") {
                            Task {
                                await model.loadBooks()
                            }
                        }
                    }
                
                case .loaded, .loadingMore, .loadMoreFailed, .finished:
                    contentView
                }
            }
            .navigationTitle("Books")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        isShowingFilters = true
                    } label: {
                        Label("Filters", systemImage: "line.3.horizontal.decrease")
                    }
                }
            }
        }
        .sheet(isPresented: $isShowingFilters) {
            BookFiltersView(filters: model.filters) { filters in
                Task { await model.applyFilters(filters) }
            }
        }
        .task {
            if model.state == .idle {
                await model.loadBooks()
            }
        }
    }
    
    var contentView: some View {
        VStack {
            List {
                Text("count = \(model.booksWishList.count)")
                ForEach(model.books) { book in
                    BookRowView(
                        book: book,
                        isInReadingList: model.isInWishList(book),
                        onToggleWishList: {
                            model.toggleWishList(book)
                        },
                        onOpenBookDetails: {
                            model.openBookDetails(book)
                        }
                    )
                }
                
                if model.state != .finished {
                    loadMoreView
                }
            }
            .listStyle(.plain)
            .overlay {
                if model.books.isEmpty && model.state == .finished {
                    ContentUnavailableView {
                        Label("No books found", systemImage: "books.vertical")
                    } description: {
                        Text("Try a different year, language, or subject.")
                    } actions: {
                        Button("Change filters") { isShowingFilters = true }
                        Button("Reset filters") {
                            Task { await model.applyFilters(BookFilters()) }
                        }
                        .disabled(model.filters == BookFilters())
                    }
                }
            }
            
            Button(action: model.openBooksWishListScreen) {
                Text("Books Wish List")
            }
            
            //            NavigationLink(destination: BooksWishListView()) {
            //                Text("Books Wish List")
            //            }
        }
        .navigationDestination(for: BooksRoute.self) { route in
            switch route {
            case .wishList:
                BooksWishListView(model: BooksWishListViewModel(storage: model.storage))
            case let .bookDetails(book):
                BookDetailsView(model: BookDetailsViewModel(book: book, storage: model.storage))
            }
        }
    }
    
    private var loadMoreView: some View {
        HStack {
            Spacer()
            if model.state == .loadMoreFailed {
                Button("Couldn't load more. Try again") {
                    Task { await model.loadMoreBooks() }
                }
            } else {
                ProgressView()
            }
            Spacer()
        }
        .listRowSeparator(.hidden)
        .task(id: model.nextOffset) {
            await model.loadMoreBooks()
        }
    }
    
}
