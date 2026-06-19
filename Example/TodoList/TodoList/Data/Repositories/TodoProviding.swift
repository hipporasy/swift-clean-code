//
//  TodoProviding.swift
//  TodoList
//
//  Created by Marasy Phi on 19/6/2026.
//

import Foundation

protocol TodoProviding {
    func fetchAll() async throws -> [Todo]
    func add(_ todo: Todo) async throws
    func toggle(todoId: UUID) async throws
    func delete(todoId: UUID) async throws
}
