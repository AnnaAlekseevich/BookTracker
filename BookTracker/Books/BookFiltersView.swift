import SwiftUI

struct BookFiltersView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var draft: BookFilters
    @State private var contentHeight: CGFloat = 560

    let onApply: (BookFilters) -> Void

    init(filters: BookFilters, onApply: @escaping (BookFilters) -> Void) {
        _draft = State(initialValue: filters)
        self.onApply = onApply
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    GroupBox {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("From \(draft.earliestYear.formatted(.number.grouping(.never)))")
                                .monospacedDigit()
                            Slider(
                                value: Binding(
                                    get: { Double(draft.earliestYear) },
                                    set: { draft.earliestYear = Int($0) }
                                ),
                                in: Double(BookFilters.yearRange.lowerBound)...Double(BookFilters.yearRange.upperBound),
                                step: 1
                            ) {
                                Text("Earliest first publication year")
                            }
                            .accessibilityValue(Text(draft.earliestYear.formatted(.number.grouping(.never))))
                            Text("Includes books first published through \(BookFilters.currentYear.formatted(.number.grouping(.never))).")
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    } label: {
                        Label("First publication year", systemImage: "calendar")
                    }

                    GroupBox {
                        Toggle("Only free ebooks", isOn: $draft.onlyFreeEbooks)
                    }

                    GroupBox {
                        Picker("Sort order", selection: $draft.sort) {
                            ForEach(BookFilters.Sort.allCases) { sort in
                                Text(sort.title).tag(sort)
                            }
                        }
                        .pickerStyle(.segmented)
                    } label: {
                        Label("Sort by first publication", systemImage: "arrow.up.arrow.down")
                    }

                    GroupBox {
                        VStack(spacing: 12) {
                            Picker("Language", selection: $draft.language) {
                                ForEach(BookFilters.Language.allCases) { language in
                                    Text(language.title).tag(language)
                                }
                            }
                            Divider()
                            Picker("Subject", selection: $draft.subject) {
                                ForEach(BookFilters.Subject.allCases) { subject in
                                    Text(subject.title).tag(subject)
                                }
                            }
                        }
                        .pickerStyle(.menu)
                        .frame(maxWidth: .infinity)
                    }

                    Button("Reset filters") {
                        draft = BookFilters()
                    }
                    .frame(maxWidth: .infinity)
                }
                .padding()
                .background {
                    GeometryReader { geometry in
                        Color.clear
                            .onChange(of: geometry.size.height, initial: true) { _, height in
                                if height > 0 {
                                    contentHeight = height.rounded(.up)
                                }
                            }
                    }
                }
            }
            .navigationTitle("Filters")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Apply") {
                        onApply(draft)
                        dismiss()
                    }
                }
            }
        }
        .presentationDetents([.height(max(320, contentHeight + 64)), .large])
        .presentationDragIndicator(.visible)
    }
}
