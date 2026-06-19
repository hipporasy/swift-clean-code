//
//  TodoPersisting.swift
//  TodoList
//
//  Created by Marasy Phi on 19/6/2026.
//

protocol TodoPersisting {
    func load() async throws -> [Todo]
    func save(_ todos: [Todo]) async throws
}
