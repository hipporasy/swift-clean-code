//
//  TodoListViewModel.swift
//  TodoList
//
//  Created by Marasy Phi on 19/6/2026.
//

import Foundation
import OSLog

@Observable @MainActor
final class TodoListViewModel {
    private(set) var state: ListState = .idle
    var newItemTitle = ""
    var filter = TodoFilter()

    private let repository: any TodoProviding
    private let logger = Logger(subsystem: "dev.hipporasy.TodoList", category: "TodoList")

    init(repository: any TodoProviding) {
        self.repository = repository
    }

    func load() {
        Task {
            state = .loading
            do {
                let todos = try await repository.fetchAll()
                state = .loaded(todos)
            } catch {
                logger.error("Load failed: \(error.localizedDescription, privacy: .public)")
                state = .failed(asLoadError(error), [])
            }
        }
    }

    func addTodo() {
        let title = newItemTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !title.isEmpty else { return }
        newItemTitle = ""
        let todo = Todo(title: title)
        Task {
            do {
                try await repository.add(todo)
                try await refreshTodos()
            } catch {
                logger.error("Add failed: \(error.localizedDescription, privacy: .public)")
                state = .failed(asSaveError(error), state.todos)
            }
        }
    }

    func toggleTodo(todoId: UUID) {
        Task {
            do {
                try await repository.toggle(todoId: todoId)
                try await refreshTodos()
            } catch {
                logger.error("Toggle failed: \(error.localizedDescription, privacy: .public)")
                state = .failed(asSaveError(error), state.todos)
            }
        }
    }

    func deleteTodos(at offsets: IndexSet) {
        let todos = state.todos
        Task {
            do {
                for index in offsets {
                    try await repository.delete(todoId: todos[index].id)
                }
                try await refreshTodos()
            } catch {
                logger.error("Delete failed: \(error.localizedDescription, privacy: .public)")
                state = .failed(asSaveError(error), state.todos)
            }
        }
    }

    var filteredTodos: [Todo] {
        filter.apply(to: state.todos)
    }

    func dismissError() {
        guard case .failed(_, let todos) = state else { return }
        state = .loaded(todos)
    }

    private func refreshTodos() async throws {
        let todos = try await repository.fetchAll()
        state = .loaded(todos)
    }

    private func asLoadError(_ error: Error) -> TodoError {
        (error as? TodoError) ?? .loadFailure(underlying: error)
    }

    private func asSaveError(_ error: Error) -> TodoError {
        (error as? TodoError) ?? .saveFailure(underlying: error)
    }
}
