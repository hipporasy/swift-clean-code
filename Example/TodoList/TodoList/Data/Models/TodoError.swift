//
//  TodoError.swift
//  TodoList
//
//  Created by Marasy Phi on 19/6/2026.
//

import Foundation

enum TodoError: Error {
    case itemNotFound
    case loadFailure(underlying: Error)
    case saveFailure(underlying: Error)
}

extension TodoError: LocalizedError {
    var errorDescription: String? {
        switch self {
        case .itemNotFound: return "Item not found."
        case .loadFailure: return "Failed to load todos."
        case .saveFailure: return "Failed to save changes."
        }
    }
}
