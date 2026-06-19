//
//  TodoRepository.swift
//  TodoList
//
//  Created by Marasy Phi on 19/6/2026.
//

import Foundation

final class TodoRepository: TodoProviding {
    private let persistence: any TodoPersisting

    init(persistence: any TodoPersisting) {
        self.persistence = persistence
    }

    func fetchAll() async throws -> [Todo] {
        try await persistence.load()
    }

    func add(_ todo: Todo) async throws {
        var todos = try await persistence.load()
        todos.append(todo)
        try await persistence.save(todos)
    }

    func toggle(todoId: UUID) async throws {
        var todos = try await persistence.load()
        guard let index = todos.firstIndex(where: { $0.id == todoId }) else {
            throw TodoError.itemNotFound
        }
        todos[index].isCompleted.toggle()
        try await persistence.save(todos)
    }

    func delete(todoId: UUID) async throws {
        var todos = try await persistence.load()
        todos.removeAll { $0.id == todoId }
        try await persistence.save(todos)
    }
}
