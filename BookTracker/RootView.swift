//
//  RootView.swift
//  BookTracker
//
//  Created by Anna Alekseyevich on 05/10/2026.
//

import SwiftUI

struct RootView: View {
    let storage: BooksWishListStorage
    var body: some View {
        BooksView(storage: storage)
    }
}

//#Preview {
//    RootView()
//}
