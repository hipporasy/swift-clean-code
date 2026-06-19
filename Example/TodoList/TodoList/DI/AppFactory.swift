//
//  AppFactory.swift
//  TodoList
//
//  Created by Marasy Phi on 19/6/2026.
//

import SwiftUI

enum AppFactory {
    static func makeTodoListView() -> TodoListView {
        TodoListView(viewModel: PresentationFactory.makeTodoListViewModel())
    }
}
