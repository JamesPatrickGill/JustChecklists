import SwiftUI

struct ChecklistRowView: View {
    @Binding var item: ChecklistItem

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: item.isCompleted ? "checkmark.circle.fill" : "circle")
                .font(.title3)
                .foregroundColor(item.isCompleted ? .green : .gray)

            Text(item.text)
                .strikethrough(item.isCompleted)
                .foregroundColor(item.isCompleted ? .secondary : .primary)

            Spacer()
        }
        .contentShape(Rectangle())
        .onTapGesture { item.isCompleted.toggle() }
        .padding(.vertical, 4)
    }
}
