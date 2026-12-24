import SwiftUI

struct BookFiltersView: View {
    @Environment(\.dismiss) private var dismiss
    @State var model: BookFiltersViewModel

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    publicationYearSection
                    freeEbooksSection
                    sortingSection
                    languageAndSubjectSection
                    resetButton
                }
                .padding()
            }
            .navigationTitle("Filters")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { toolbarContent }
        }
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
    }

    private var publicationYearSection: some View {
        let year = model.draft.earliestYear.formatted(.number.grouping(.never))
        let range = BookFilters.yearRange

        return GroupBox {
            VStack(alignment: .leading, spacing: 12) {
                Text("From \(year)")
                    .monospacedDigit()
                Slider(
                    value: Binding(
                        get: { Double(model.draft.earliestYear) },
                        set: { model.draft.earliestYear = Int($0.rounded()) }
                    ),
                    in: Double(range.lowerBound)...Double(range.upperBound)
                ) {
                    Text("Earliest first publication year")
                }
                .accessibilityValue(Text(year))
                Text("Includes books first published through \(BookFilters.currentYear.formatted(.number.grouping(.never))).")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        } label: {
            Label("First publication year", systemImage: "calendar")
        }
    }

    private var freeEbooksSection: some View {
        GroupBox {
            Toggle("Only free ebooks", isOn: $model.draft.onlyFreeEbooks)
        }
    }

    private var sortingSection: some View {
        GroupBox {
            Picker("Sort order", selection: $model.draft.sort) {
                ForEach(BookFilters.Sort.allCases) { sort in
                    Text(sort.title).tag(sort)
                }
            }
            .pickerStyle(.segmented)
        } label: {
            Label("Sort by first publication", systemImage: "arrow.up.arrow.down")
        }
    }

    private var languageAndSubjectSection: some View {
        GroupBox {
            VStack(spacing: 12) {
                Picker("Language", selection: $model.draft.language) {
                    ForEach(model.languages) { language in
                        Text(language.title).tag(language)
                    }
                }
                Divider()
                Picker("Subject", selection: $model.draft.subject) {
                    ForEach(model.subjects) { subject in
                        Text(subject.title).tag(subject)
                    }
                }
            }
            .pickerStyle(.menu)
            .frame(maxWidth: .infinity)
        }
    }

    private var resetButton: some View {
        Button("Reset filters", action: model.reset)
            .frame(maxWidth: .infinity)
    }

    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {
        ToolbarItem(placement: .cancellationAction) {
            Button("Cancel") { dismiss() }
        }
        ToolbarItem(placement: .confirmationAction) {
            Button("Apply") {
                model.apply()
                dismiss()
            }
        }
    }
}
