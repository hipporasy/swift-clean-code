//
//  AddTodoSection.swift
//  TodoList
//
//  Created by Marasy Phi on 19/6/2026.
//

import SwiftUI

struct AddTodoSection: View {
    @Bindable var viewModel: TodoListViewModel

    var body: some View {
        Section {
            HStack(spacing: Spacing.sm) {
                TextField("New todo", text: $viewModel.newItemTitle)
                    .submitLabel(.done)
                    .onSubmit { viewModel.addTodo() }
                Button(action: viewModel.addTodo) {
                    Image(systemName: "plus.circle.fill")
                        .font(.title2)
                }
                .frame(minWidth: Metrics.minimumTapTarget, minHeight: Metrics.minimumTapTarget)
                .contentShape(Rectangle())
                .accessibilityLabel("Add todo")
                .disabled(viewModel.newItemTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
        }
    }
}
