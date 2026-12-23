import XCTest
import SwiftData
@testable import BookTracker

final class BookFiltersTests: XCTestCase {
    func testDefaultQueryPreservesExistingSearch() throws {
        let query = try queryItems(filters: BookFilters())
        let year = Calendar(identifier: .gregorian).component(.year, from: .now)
        XCTAssertEqual(BookFilters.yearRange, 1500...year)
        XCTAssertEqual(query["q"], "first_publish_year:[\(year - 1) TO \(year)] subject:fiction language:eng")
        XCTAssertEqual(query["sort"], "new")
        XCTAssertEqual(query["offset"], "40")
        XCTAssertEqual(query["limit"], "20")
    }

    func testAllSelectedFiltersReachEncodedURL() throws {
        let filters = BookFilters(
            earliestYear: 1950,
            onlyFreeEbooks: true,
            sort: .oldest,
            language: .ukrainian,
            subject: .fantasy
        )
        let query = try queryItems(filters: filters)
        XCTAssertEqual(query["q"], "first_publish_year:[1950 TO \(BookFilters.currentYear)] subject:fantasy language:ukr ebook_access:public")
        XCTAssertEqual(query["sort"], "old")
    }

    func testAnyLanguageAndSubjectOmitRestrictions() throws {
        let filters = BookFilters(language: .any, subject: .any)
        let query = try queryItems(filters: filters)
        XCTAssertEqual(query["q"], "first_publish_year:[\(filters.earliestYear) TO \(BookFilters.currentYear)]")
    }

    private func queryItems(filters: BookFilters) throws -> [String: String] {
        let url = try Endpoint.searchBooks(offset: 40, limit: 20, filters: filters)
            .url(baseURL: XCTUnwrap(URL(string: "https://openlibrary.org")))
        let components = try XCTUnwrap(URLComponents(url: url, resolvingAgainstBaseURL: false))
        return Dictionary(uniqueKeysWithValues: (components.queryItems ?? []).map { ($0.name, $0.value ?? "") })
    }
}

@MainActor
final class BookFilterStoreTests: XCTestCase {
    func testApplyRestartsPaginationAndUsesFiltersForEveryPage() async throws {
        let repository = ControlledBooksRepository()
        let model = try makeModel(repository: repository)
        let initial = Task { await model.loadBooks() }
        await repository.waitForRequests(1)
        await repository.succeed(0, ids: ["original"], total: 100)
        await initial.value

        let filters = BookFilters(earliestYear: 1900, onlyFreeEbooks: true, sort: .oldest, language: .french, subject: .history)
        let reload = Task { await model.applyFilters(filters) }
        await repository.waitForRequests(2)
        XCTAssertEqual(model.filters, filters)
        XCTAssertTrue(model.books.isEmpty)
        XCTAssertEqual(model.nextOffset, 0)
        XCTAssertEqual(model.state, .loading)

        await repository.succeed(1, ids: ["filtered"], total: 100)
        await reload.value
        await model.applyFilters(filters)

        let more = Task { await model.loadMoreBooks() }
        await repository.waitForRequests(3)
        let requests = await repository.requests
        XCTAssertEqual(requests.map(\.offset), [0, 0, 1])
        XCTAssertEqual(requests[1].limit, 20)
        XCTAssertEqual(requests[1].filters, filters)
        XCTAssertEqual(requests[2].filters, filters)
        await repository.succeed(2, ids: ["filtered", "next"], total: 3)
        await more.value
        XCTAssertEqual(model.books.map(\.id), ["filtered", "next"])
        XCTAssertEqual(model.nextOffset, 3)
        XCTAssertEqual(model.state, .finished)
    }

    func testObsoleteFirstPageCannotReplaceNewResults() async throws {
        let repository = ControlledBooksRepository()
        let model = try makeModel(repository: repository)
        let old = Task { await model.loadBooks() }
        await repository.waitForRequests(1)
        let current = Task { await model.applyFilters(BookFilters(subject: .science)) }
        await repository.waitForRequests(2)
        await repository.succeed(1, ids: ["current"], total: 1)
        await current.value
        await repository.succeed(0, ids: ["obsolete"], total: 100)
        await old.value
        XCTAssertEqual(model.books.map(\.id), ["current"])
        XCTAssertEqual(model.state, .finished)
    }

    func testObsoleteLoadMoreCannotAppendOrReportFailure() async throws {
        for shouldFail in [false, true] {
            let repository = ControlledBooksRepository()
            let model = try makeModel(repository: repository)
            let initial = Task { await model.loadBooks() }
            await repository.waitForRequests(1)
            await repository.succeed(0, ids: ["original"], total: 100)
            await initial.value
            let old = Task { await model.loadMoreBooks() }
            await repository.waitForRequests(2)
            let current = Task { await model.applyFilters(BookFilters(subject: .science)) }
            await repository.waitForRequests(3)
            await repository.succeed(2, ids: ["current"], total: 1)
            await current.value
            if shouldFail {
                await repository.fail(1, error: URLError(.notConnectedToInternet))
            } else {
                await repository.succeed(1, ids: ["obsolete"], total: 100)
            }
            await old.value
            XCTAssertEqual(model.books.map(\.id), ["current"])
            XCTAssertEqual(model.nextOffset, 1)
            XCTAssertEqual(model.state, .finished)
        }
    }

    func testCancelledSearchReturnsToIdle() async throws {
        let repository = ControlledBooksRepository()
        let model = try makeModel(repository: repository)
        let load = Task { await model.loadBooks() }
        await repository.waitForRequests(1)
        load.cancel()
        await repository.succeed(0, ids: ["cancelled"], total: 1)
        await load.value
        XCTAssertTrue(model.books.isEmpty)
        XCTAssertEqual(model.state, .idle)
    }

    func testEmptyResultsFinishAndErrorsCanRetry() async throws {
        let repository = ControlledBooksRepository()
        let model = try makeModel(repository: repository)
        let load = Task { await model.loadBooks() }
        await repository.waitForRequests(1)
        await repository.fail(0, error: URLError(.notConnectedToInternet))
        await load.value
        guard case .error = model.state else { return XCTFail("Expected a loading error") }
        let retry = Task { await model.loadBooks() }
        await repository.waitForRequests(2)
        await repository.succeed(1, ids: [], total: 0)
        await retry.value
        XCTAssertTrue(model.books.isEmpty)
        XCTAssertEqual(model.nextOffset, 0)
        XCTAssertEqual(model.state, .finished)
    }

    private func makeModel(repository: ControlledBooksRepository) throws -> BooksViewModel {
        let configuration = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: WishListBook.self, configurations: configuration)
        let storage = BooksWishListStorage(context: container.mainContext)
        return BooksViewModel(storage: storage, repository: repository)
    }
}

private actor ControlledBooksRepository: BooksRepository {
    struct Request {
        let offset: Int
        let limit: Int
        let filters: BookFilters
    }

    private(set) var requests: [Request] = []
    private var pending: [Int: CheckedContinuation<BooksPage, Error>] = [:]
    private var waiters: [(Int, CheckedContinuation<Void, Never>)] = []

    func loadBooks(offset: Int, limit: Int, filters: BookFilters) async throws -> BooksPage {
        try await withCheckedThrowingContinuation { continuation in
            let index = requests.count
            requests.append(Request(offset: offset, limit: limit, filters: filters))
            pending[index] = continuation
            let ready = waiters.filter { requests.count >= $0.0 }
            waiters.removeAll { requests.count >= $0.0 }
            ready.forEach { $0.1.resume() }
        }
    }

    func loadBookDetails(id: String) async throws -> BookDetails {
        throw URLError(.unsupportedURL)
    }

    func waitForRequests(_ count: Int) async {
        if requests.count >= count { return }
        await withCheckedContinuation { waiters.append((count, $0)) }
    }

    func succeed(_ index: Int, ids: [String], total: Int) {
        let books = ids.map { Book(id: $0, title: $0, description: "", coverURL: nil) }
        pending.removeValue(forKey: index)?.resume(returning: BooksPage(books: books, totalCount: total))
    }

    func fail(_ index: Int, error: Error) {
        pending.removeValue(forKey: index)?.resume(throwing: error)
    }
}
