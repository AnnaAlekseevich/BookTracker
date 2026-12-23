import SwiftUI

struct BookFiltersView: View {
    @Environment(\.dismiss) private var dismiss
    @State var model: BookFiltersViewModel
    @State private var contentHeight: CGFloat = 560

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    GroupBox {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("From \(model.draft.earliestYear.formatted(.number.grouping(.never)))")
                                .monospacedDigit()
                            Slider(
                                value: Binding(
                                    get: { Double(model.draft.earliestYear) },
                                    set: { model.draft.earliestYear = Int($0) }
                                ),
                                in: Double(BookFilters.yearRange.lowerBound)...Double(BookFilters.yearRange.upperBound),
                                step: 1
                            ) {
                                Text("Earliest first publication year")
                            }
                            .accessibilityValue(Text(model.draft.earliestYear.formatted(.number.grouping(.never))))
                            Text("Includes books first published through \(BookFilters.currentYear.formatted(.number.grouping(.never))).")
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    } label: {
                        Label("First publication year", systemImage: "calendar")
                    }

                    GroupBox {
                        Toggle("Only free ebooks", isOn: $model.draft.onlyFreeEbooks)
                    }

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

                    Button("Reset filters", action: model.reset)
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
                        model.apply()
                        dismiss()
                    }
                }
            }
        }
        .presentationDetents([.height(max(320, contentHeight + 64)), .large])
        .presentationDragIndicator(.visible)
    }
}
