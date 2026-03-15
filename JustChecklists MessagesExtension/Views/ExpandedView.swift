import SwiftUI

struct ExpandedView: View {
    @State var checklist: Checklist
    @State private var newItemText = ""
    var isNew: Bool
    var onSend: (Checklist) -> Void

    var canSend: Bool {
        !checklist.title.trimmingCharacters(in: .whitespaces).isEmpty &&
        !checklist.items.isEmpty
    }

    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                List {
                    if isNew {
                        Section("List Name") {
                            TextField("e.g. Groceries", text: $checklist.title)
                        }
                    }

                    Section {
                        ForEach($checklist.items) { $item in
                            ChecklistRowView(item: $item)
                        }
                    } header: {
                        if !checklist.items.isEmpty {
                            Text("\(checklist.completedCount)/\(checklist.totalCount) completed")
                        }
                    }

                    Section {
                        HStack(spacing: 12) {
                            Image(systemName: "plus.circle")
                                .font(.title3)
                                .foregroundColor(.blue)
                            TextField("Add item", text: $newItemText)
                                .textFieldStyle(.plain)
                                .onSubmit {
                                    addItem()
                                }
                        }
                    }
                }

                Button {
                    onSend(checklist)
                } label: {
                    Text(isNew ? "Send Checklist" : "Send Update")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(canSend ? Color.blue : Color.gray.opacity(0.3))
                        .foregroundColor(.white)
                        .cornerRadius(12)
                }
                .disabled(!canSend)
                .padding()
            }
            .navigationTitle(isNew ? "New Checklist" : checklist.title)
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private func addItem() {
        let text = newItemText.trimmingCharacters(in: .whitespaces)
        guard !text.isEmpty else { return }
        checklist.items.append(ChecklistItem(text: text))
        newItemText = ""
    }
}
