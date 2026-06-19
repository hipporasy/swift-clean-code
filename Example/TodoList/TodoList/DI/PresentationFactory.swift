//
//  PresentationFactory.swift
//  TodoList
//
//  Created by Marasy Phi on 19/6/2026.
//

enum PresentationFactory {
    static func makeTodoListViewModel() -> TodoListViewModel {
        TodoListViewModel(repository: DataFactory.makeTodoRepository())
    }
}
