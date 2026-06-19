//
//  TodoItemRow.swift
//  TodoList
//
//  Created by Marasy Phi on 19/6/2026.
//

import SwiftUI

struct TodoItemRow: View {
    let todo: Todo
    let onToggle: () -> Void

    var body: some View {
        Button(action: onToggle) {
            HStack(spacing: Spacing.md) {
                completionIcon
                titleText
                Spacer()
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .frame(minHeight: Metrics.minimumTapTarget)
        .accessibilityLabel(accessibilityLabel)
        .accessibilityHint("Double tap to toggle completion")
    }

    private var completionIcon: some View {
        Image(systemName: todo.isCompleted ? "checkmark.circle.fill" : "circle")
            .foregroundStyle(todo.isCompleted ? Color.accentColor : .secondary)
            .font(.title3)
            .symbolRenderingMode(.monochrome)
    }

    private var titleText: some View {
        Text(todo.title)
            .font(.body)
            .foregroundStyle(todo.isCompleted ? .secondary : .primary)
            .strikethrough(todo.isCompleted, color: .secondary)
    }

    private var accessibilityLabel: String {
        todo.isCompleted ? "Completed: \(todo.title)" : todo.title
    }
}
