//
//  SearchViewModel.swift
//  SearchFeature
//
//  Created by Viswa Kodela on 2026-05-18.
//

import SwiftUI
import CoreNavigation

@Observable
final class SearchViewModel {

    // MARK: Injected
    private let router: NavigationRouter

    var searchText: String = ""
    private var isViewAppeared: Bool = false

    init(router: NavigationRouter) {
        self.router = router
    }

    func onViewAppear() {
        guard !isViewAppeared else {
            return
        }
        isViewAppeared = true
    }
}
