//
//  DataFactory.swift
//  TodoList
//
//  Created by Marasy Phi on 19/6/2026.
//

import Foundation

enum DataFactory {
    static func makeTodoPersistence() -> any TodoPersisting {
        InMemoryTodoPersistence(seed: SampleData.todos)
    }

    static func makeTodoRepository() -> any TodoProviding {
        TodoRepository(persistence: makeTodoPersistence())
    }
}

private enum SampleData {
    static let todos: [Todo] = [
        Todo(title: "Buy milk"),
        Todo(title: "Ship the skill", isCompleted: true),
        Todo(title: "Write tests"),
    ]
}
