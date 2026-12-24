import Observation

@MainActor
@Observable
final class BookFiltersViewModel {
    var draft: BookFilters
    let languages = BookFilters.Language.allCases
    let subjects = BookFilters.Subject.allCases

    private let onApply: (BookFilters) -> Void

    init(filters: BookFilters, onApply: @escaping (BookFilters) -> Void) {
        draft = filters
        self.onApply = onApply
    }

    func reset() {
        draft = BookFilters()
    }

    func apply() {
        onApply(draft)
    }
}
