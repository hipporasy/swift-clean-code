//
//  InMemoryTodoPersistence.swift
//  TodoList
//
//  Created by Marasy Phi on 19/6/2026.
//

final class InMemoryTodoPersistence: TodoPersisting {
    private var todos: [Todo]

    init(seed: [Todo] = []) {
        self.todos = seed
    }

    func load() async throws -> [Todo] {
        todos
    }

    func save(_ todos: [Todo]) async throws {
        self.todos = todos
    }
}
