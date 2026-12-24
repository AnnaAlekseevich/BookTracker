import Foundation

struct BookFilters: Equatable, Sendable {
    static var currentYear: Int { Calendar(identifier: .gregorian).component(.year, from: .now) }
    static var yearRange: ClosedRange<Int> { 1500...currentYear }

    var earliestYear = Self.currentYear - 1
    var onlyFreeEbooks = false
    var sort: Sort = .newest
    var language: Language = .english
    var subject: Subject = .fiction

    enum Sort: String, CaseIterable, Identifiable, Sendable {
        case newest = "new"
        case oldest = "old"

        var id: Self { self }
        var title: String { self == .newest ? "Newest" : "Oldest" }
    }

    enum Language: String, CaseIterable, Identifiable, Sendable {
        case any = ""
        case english = "eng"
        case french = "fre"
        case german = "ger"
        case spanish = "spa"
        case ukrainian = "ukr"

        var id: Self { self }

        var title: String {
            switch self {
            case .any: "Any language"
            case .english: "English"
            case .french: "French"
            case .german: "German"
            case .spanish: "Spanish"
            case .ukrainian: "Ukrainian"
            }
        }
    }

    enum Subject: String, CaseIterable, Identifiable, Sendable {
        case any = ""
        case fiction
        case fantasy
        case mystery
        case romance
        case history
        case science

        var id: Self { self }
        var title: String { self == .any ? "Any subject" : rawValue.capitalized }
    }
}
