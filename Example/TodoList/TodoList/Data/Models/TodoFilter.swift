//
//  TodoFilter.swift
//  TodoList
//
//  Created by Marasy Phi on 22/6/2026.
//

import Foundation

struct TodoFilter {
    var searchText: String = ""
    var showCompleted: Bool = true
    var sortOrder: SortOrder = .createdAt

    enum SortOrder: CaseIterable {
        case createdAt, title

        var label: String {
            switch self {
            case .createdAt: "Date"
            case .title: "Title"
            }
        }
    }

    func apply(to todos: [Todo]) -> [Todo] {
        todos
            .filter { showCompleted || !$0.isCompleted }
            .filter { searchText.isEmpty || $0.title.localizedCaseInsensitiveContains(searchText) }
            .sorted {
                switch sortOrder {
                case .createdAt: $0.createdAt < $1.createdAt
                case .title: $0.title.localizedCompare($1.title) == .orderedAscending
                }
            }
    }

    var isActive: Bool { !searchText.isEmpty || !showCompleted }
}
