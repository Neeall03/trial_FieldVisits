import SwiftUI

struct NewVisitView: View {
    @EnvironmentObject private var viewModel: VisitsViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var shopName = ""
    @State private var outcome: VisitOutcome = .completed
    @State private var note = ""
    @State private var photoData: Data?

    private var trimmedShopName: String {
        shopName.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var body: some View {
        Form {
            Section("Shop") {
                TextField("Shop name", text: $shopName)
                    .textContentType(.organizationName)
                    .textInputAutocapitalization(.words)
                    .autocorrectionDisabled()
                    .accessibilityIdentifier("shopNameField")
            }

            Section("Outcome") {
                Picker("Outcome", selection: $outcome) {
                    ForEach(VisitOutcome.allCases) { option in
                        Text(option.title).tag(option)
                    }
                }
                .pickerStyle(.segmented)
                .accessibilityIdentifier("outcomePicker")
            }

            Section("Note") {
                TextField("Add a note (optional)", text: $note, axis: .vertical)
                    .lineLimit(3...6)
                    .accessibilityIdentifier("noteField")
            }

            Section("Shop photo") {
                PhotoAttachmentPicker(photoData: $photoData)
            }

            Section {
                Label("Your visit is saved on this phone first. Sync can finish when connectivity returns.", systemImage: "iphone.and.arrow.right.inward")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .navigationTitle("Log a visit")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Cancel") { dismiss() }
            }
            ToolbarItem(placement: .confirmationAction) {
                Button("Save") { saveVisit() }
                    .disabled(trimmedShopName.isEmpty)
                    .accessibilityIdentifier("saveVisitButton")
            }
        }
    }

    private func saveVisit() {
        if viewModel.addVisit(shopName: shopName, outcome: outcome, note: note, photoData: photoData) {
            dismiss()
        }
    }
}
