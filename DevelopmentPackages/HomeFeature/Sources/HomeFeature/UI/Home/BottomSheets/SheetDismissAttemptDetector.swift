//
//  SheetDismissAttemptDetector.swift
//  HomeFeature
//
//  Bridges UIKit's presentationControllerDidAttemptToDismiss into SwiftUI.
//  When interactiveDismissDisabled is active and the user swipes down,
//  UIKit calls that delegate method instead of dismissing — we forward it
//  to a SwiftUI closure so the sheet can show its unsaved-changes warning.
//

import SwiftUI
import UIKit

struct SheetDismissAttemptDetector: UIViewControllerRepresentable {

    var onAttemptToDismiss: @MainActor () -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator(onAttemptToDismiss: onAttemptToDismiss)
    }

    func makeUIViewController(context: Context) -> UIViewController {
        UIViewController()
    }

    func updateUIViewController(_ uiViewController: UIViewController, context: Context) {
        context.coordinator.onAttemptToDismiss = onAttemptToDismiss
        // Defer so the VC is already in the hierarchy before we walk up to its root.
        Task { @MainActor in
            var root: UIViewController = uiViewController
            while let parent = root.parent { root = parent }
            root.presentationController?.delegate = context.coordinator
        }
    }

    // MARK: - Coordinator

    @MainActor
    final class Coordinator: NSObject {
        var onAttemptToDismiss: @MainActor () -> Void

        init(onAttemptToDismiss: @escaping @MainActor () -> Void) {
            self.onAttemptToDismiss = onAttemptToDismiss
        }
    }
}

// UIAdaptivePresentationControllerDelegate is an ObjC protocol with no actor
extension SheetDismissAttemptDetector.Coordinator: UIAdaptivePresentationControllerDelegate {
    func presentationControllerDidAttemptToDismiss(_ presentationController: UIPresentationController) {
        onAttemptToDismiss()
    }
}
