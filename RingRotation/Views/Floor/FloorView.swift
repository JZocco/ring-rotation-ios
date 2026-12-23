import SwiftUI

/// The Floor tab: set up who is working, their employee numbers and the order.
struct FloorView: View {
    @Bindable var viewModel: FloorViewModel
    @FocusState private var focusedField: Field?

    private enum Field { case name, number }

    var body: some View {
        NavigationStack {
            List {
                addSection
                rosterSection
                logSection
                shiftSection
            }
            .navigationTitle("Floor")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Undo", systemImage: "arrow.uturn.backward", action: viewModel.undo)
                        .disabled(!viewModel.canUndo)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    EditButton()
                        .disabled(viewModel.sellers.isEmpty)
                }
            }
            .sheet(item: $viewModel.editing) { draft in
                SellerEditorView(draft: draft, onSave: viewModel.save)
            }
            .alert(
                "Remove \(viewModel.pendingRemoval?.name ?? "seller")?",
                isPresented: removalAlertBinding
            ) {
                Button("Remove", role: .destructive, action: viewModel.confirmRemoval)
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("They'll come off the floor and out of the rotation. You can undo this.")
            }
            .alert("Start a new shift?", isPresented: $viewModel.isConfirmingNewShift) {
                Button("Start new shift", action: viewModel.startNewShift)
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("Sales counts and the ring log go back to zero. Sellers stay, and everyone comes off break.")
            }
            .alert("Clear everyone?", isPresented: $viewModel.isConfirmingClearAll) {
                Button("Clear everyone", role: .destructive, action: viewModel.clearAll)
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("Removes every seller, count and ring log entry. You can undo this right after.")
            }
        }
    }

    // MARK: - Sections

    private var addSection: some View {
        Section {
            TextField("Seller name", text: $viewModel.newName)
                .textContentType(.name)
                .textInputAutocapitalization(.words)
                .submitLabel(.next)
                .focused($focusedField, equals: .name)
                .onSubmit { focusedField = .number }
            TextField("Employee #", text: $viewModel.newEmployeeNumber)
                .keyboardType(.numberPad)
                .monospacedDigit()
                .focused($focusedField, equals: .number)
            Button {
                viewModel.addSeller()
                focusedField = .name
            } label: {
                Label("Add to floor", systemImage: "person.badge.plus")
            }
            .disabled(!viewModel.canAdd)
        } header: {
            Text("Add a seller")
        } footer: {
            Text("New sellers join at the end of the rotation.")
        }
    }

    private var rosterSection: some View {
        Section {
            if viewModel.sellers.isEmpty {
                Text("No sellers yet. Add the first one above.")
                    .foregroundStyle(.secondary)
            }
            ForEach(viewModel.sellers) { seller in
                Button {
                    viewModel.beginEditing(seller)
                } label: {
                    RosterRow(position: viewModel.position(of: seller), seller: seller)
                }
                .tint(Color.primary)
                .swipeActions(edge: .trailing) {
                    Button("Remove", systemImage: "trash", role: .destructive) {
                        viewModel.requestRemoval(of: seller)
                    }
                    Button("Edit", systemImage: "pencil") {
                        viewModel.beginEditing(seller)
                    }
                }
                .swipeActions(edge: .leading) {
                    Button(seller.isOnBreak ? "Back" : "Break", systemImage: "cup.and.saucer") {
                        viewModel.toggleBreak(seller)
                    }
                    .tint(Theme.alert)
                }
            }
            .onMove(perform: viewModel.move)
        } header: {
            Text("Who's on the floor")
        } footer: {
            Text("Top of the list rings first. Tap Edit to drag sellers into order. Tap a seller to change their name or number, or swipe for more.")
        }
    }

    private var logSection: some View {
        Section("Ring log") {
            if viewModel.recentLog.isEmpty {
                Text("No rings yet.").foregroundStyle(.secondary)
            }
            ForEach(viewModel.recentLog) { entry in
                HStack {
                    Text(entry.kind == .skip ? "Skipped \(entry.sellerName)" : entry.sellerName)
                        .foregroundStyle(entry.kind == .skip ? Color.secondary : Color.primary)
                    if !entry.employeeNumber.isEmpty {
                        Text("#\(entry.employeeNumber)")
                            .monospacedDigit()
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    Text(entry.date, format: .dateTime.hour().minute())
                        .monospacedDigit()
                        .foregroundStyle(.secondary)
                }
                .font(.subheadline)
            }
        }
    }

    private var shiftSection: some View {
        Section {
            Button("New shift: keep sellers") {
                viewModel.isConfirmingNewShift = true
            }
            Button("Clear everyone", role: .destructive) {
                viewModel.isConfirmingClearAll = true
            }
        } header: {
            Text("Shift")
        } footer: {
            Text("Start fresh when a new shift begins.")
        }
    }

    private var removalAlertBinding: Binding<Bool> {
        Binding(
            get: { viewModel.pendingRemoval != nil },
            set: { if !$0 { viewModel.pendingRemoval = nil } }
        )
    }
}

private struct RosterRow: View {
    let position: Int
    let seller: Seller

    var body: some View {
        HStack(spacing: 12) {
            Text("\(position)")
                .font(.headline)
                .foregroundStyle(.secondary)
                .frame(width: 24)
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 8) {
                    Text(seller.name).font(.headline)
                    if seller.isOnBreak {
                        Text("On break")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(Theme.alert)
                    }
                }
                Text("#\(seller.displayNumber) · \(seller.sales) \(seller.sales == 1 ? "sale" : "sales")")
                    .font(.subheadline)
                    .monospacedDigit()
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Image(systemName: "chevron.right")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.tertiary)
        }
        .contentShape(Rectangle())
    }
}

#Preview {
    FloorView(viewModel: FloorViewModel(store: .preview()))
}
