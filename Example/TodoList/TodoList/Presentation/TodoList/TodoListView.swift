//
//  TodoListView.swift
//  TodoList
//
//  Created by Marasy Phi on 19/6/2026.
//

import SwiftUI

struct TodoListView: View {
    @State private var viewModel: TodoListViewModel

    init(viewModel: TodoListViewModel) {
        _viewModel = State(wrappedValue: viewModel)
    }

    var body: some View {
        NavigationStack {
            List {
                AddTodoSection(viewModel: viewModel)
                todoSection
            }
            .navigationTitle("My Todos")
        }
        .onAppear { viewModel.load() }
        .alert(
            "Something went wrong",
            isPresented: Binding(
                get: { viewModel.state.error != nil },
                set: { if !$0 { viewModel.dismissError() } }
            )
        ) {
            Button("OK") { viewModel.dismissError() }
        } message: {
            if let error = viewModel.state.error {
                Text(error.localizedDescription)
            }
        }
    }

    @ViewBuilder
    private var todoSection: some View {
        if viewModel.state.isLoading {
            Section {
                ProgressView("Loading...")
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, Spacing.md)
            }
        } else if viewModel.state.todos.isEmpty {
            Section {
                emptyStateView
            }
        } else {
            Section {
                ForEach(viewModel.state.todos) { todo in
                    TodoItemRow(todo: todo) {
                        viewModel.toggleTodo(todoId: todo.id)
                    }
                }
                .onDelete { offsets in
                    viewModel.deleteTodos(at: offsets)
                }
            }
        }
    }

    private var emptyStateView: some View {
        VStack(spacing: Spacing.md) {
            Image(systemName: "checkmark.circle.dashed")
                .font(.system(size: 48))
                .foregroundStyle(.secondary)
            Text("No todos yet")
                .font(.headline)
                .foregroundStyle(.secondary)
            Text("Add one above to get started")
                .font(.subheadline)
                .foregroundStyle(.tertiary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, Spacing.lg)
    }
}
