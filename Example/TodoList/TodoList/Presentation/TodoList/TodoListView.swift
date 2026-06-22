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
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    filterMenu
                }
            }
            .searchable(text: $viewModel.filter.searchText, prompt: "Search todos")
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
        } else if viewModel.filteredTodos.isEmpty {
            Section {
                emptyStateView
            }
        } else {
            Section {
                ForEach(viewModel.filteredTodos) { todo in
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

    private var filterMenu: some View {
        Menu {
            Toggle("Show Completed", isOn: $viewModel.filter.showCompleted)
            Divider()
            Picker("Sort by", selection: $viewModel.filter.sortOrder) {
                ForEach(TodoFilter.SortOrder.allCases, id: \.self) { order in
                    Text(order.label).tag(order)
                }
            }
        } label: {
            Label("Filter", systemImage: viewModel.filter.isActive ? "line.3.horizontal.decrease.circle.fill" : "line.3.horizontal.decrease.circle")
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
