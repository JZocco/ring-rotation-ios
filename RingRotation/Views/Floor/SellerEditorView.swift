import SwiftUI

/// Sheet for changing a seller's name, employee number or sales count.
struct SellerEditorView: View {
    @State private var draft: SellerDraft
    private let onSave: (SellerDraft) -> Void
    @Environment(\.dismiss) private var dismiss

    init(draft: SellerDraft, onSave: @escaping (SellerDraft) -> Void) {
        _draft = State(initialValue: draft)
        self.onSave = onSave
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Name") {
                    TextField("Name", text: $draft.name)
                        .textInputAutocapitalization(.words)
                }
                Section("Employee #") {
                    TextField("Employee #", text: $draft.employeeNumber)
                        .keyboardType(.numberPad)
                        .monospacedDigit()
                }
                Section("Sales this shift") {
                    Stepper(value: $draft.sales, in: 0...999) {
                        Text("\(draft.sales)").monospacedDigit()
                    }
                }
            }
            .navigationTitle("Edit seller")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { onSave(draft) }
                        .disabled(!draft.isValid)
                }
            }
        }
        .presentationDetents([.medium, .large])
    }
}
