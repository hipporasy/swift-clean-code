//
//  ListState.swift
//  TodoList
//
//  Created by Marasy Phi on 19/6/2026.
//

enum ListState {
    case idle
    case loading
    case loaded([Todo])
    case failed(TodoError, [Todo])

    var todos: [Todo] {
        switch self {
        case .loaded(let items): return items
        case .failed(_, let items): return items
        default: return []
        }
    }

    var isLoading: Bool {
        if case .loading = self { return true }
        return false
    }

    var error: TodoError? {
        if case .failed(let error, _) = self { return error }
        return nil
    }
}
