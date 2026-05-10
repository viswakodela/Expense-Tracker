//
//  NavigationRouter.swift
//  CoreNavigation
//
//  Created by Viswa Kodela on 2026-05-10.
//

@MainActor
public protocol NavigationRouter {
    func handle(_ action: NavigationAction)
}

public enum NavigationAction: Equatable, Sendable {
    case push(AppRoute)
    case pop
    case popToRoot
    case sheet(AppSheetRoute)
    case fullSheet(AppFullSheet)
    case dismiss
}
