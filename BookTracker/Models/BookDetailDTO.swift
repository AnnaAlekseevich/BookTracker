//
//  BookDetailDTO.swift
//  BookTracker
//
//  Created by Anna Alekseyevich on 07/12/2026.
//

import Foundation

struct BookDetailsDTO: Decodable {
    let key: String
    let title: String
    let description: TextValue?
    let covers: [Int]?
    let subjects: [String]?
    let firstPublishDate: String?
    let authors: [AuthorRef]?

    enum CodingKeys: String, CodingKey {
        case key, title, description, covers, subjects, authors
        case firstPublishDate = "first_publish_date"
    }

    // "authors": [ { "author": { "key": "/authors/OL9557098A" } } ]
    struct AuthorRef: Decodable {
        let author: Key
        struct Key: Decodable { let key: String }
    }
}

struct TextValue: Decodable {
    let value: String

    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        if let string = try? container.decode(String.self) {
            value = string
        } else {
            struct Wrapped: Decodable { let value: String }
            value = try container.decode(Wrapped.self).value
        }
    }
}
