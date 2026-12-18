//
//  RootView.swift
//  BookTracker
//
//  Created by Anna Alekseyevich on 05/10/2026.
//

import SwiftUI

struct RootView: View {
    let storage: BooksWishListStorage
    let repository: BooksRepository
    var body: some View {
        BooksView(storage: storage, repository: repository)
    }
}

//#Preview {
//    RootView()
//}
