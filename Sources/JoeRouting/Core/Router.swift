//
//  Router.swift
//  JoeRouting
//
//  Created by Youssef Mohamed on 02/12/2026.
//

import SwiftUI

public extension EnvironmentValues {
    @Entry var router: any Router = MockRouter()
}

@MainActor
public struct MockRouter: Router {
    nonisolated public init() {}

    public func showScreen<T: View>(
        segueOption: SegueOption,
        onDismiss: (@MainActor () -> Void)? = nil,
        @ViewBuilder destinationView: @escaping (any Router) -> T
    ) {
        print("Mock Router")
    }

    public func dismissScreen() {
        print("Mock Router")
    }

    public func showAlert<T: View & SendableMetatype>(_ option: AlertType, title: String, subtitle: String?, @ViewBuilder buttons: @escaping @MainActor @Sendable () -> T) {
        print("Mock Router")
    }

    public func dismissAlert() {
        print("Mock Router")
    }

    public func showModal<T: View>(@ViewBuilder destination: @escaping () -> T) {
        print("Mock Router")
    }

    public func dismissModal() {
        print("Mock Router")
    }
}

@MainActor
public protocol Router {
    func showScreen<T: View>(segueOption: SegueOption, onDismiss: (@MainActor () -> Void)?, @ViewBuilder destinationView: @escaping (any Router) -> T)
    func dismissScreen()
    func showAlert<T: View & SendableMetatype>(_ option: AlertType, title: String, subtitle: String?, @ViewBuilder buttons: @escaping @MainActor @Sendable () -> T)
    func dismissAlert()
    func showModal<T: View>(@ViewBuilder destination: @escaping () -> T)
    func dismissModal()
}

public extension Router {
    func showScreen<T: View>(
        segueOption: SegueOption,
        @ViewBuilder destinationView: @escaping (any Router) -> T
    ) {
        showScreen(segueOption: segueOption, onDismiss: nil, destinationView: destinationView)
    }

    func showAlert(_ option: AlertType = .alert, title: String, subtitle: String? = nil) {
        showAlert(option, title: title, subtitle: subtitle) {
            Button("OK") {}
        }
    }

    func showAlert<T: View & SendableMetatype>(
        _ option: AlertType = .alert,
        title: String,
        subtitle: String? = nil,
        @ViewBuilder buttons: @escaping @MainActor @Sendable () -> T
    ) {
        showAlert(option, title: title, subtitle: subtitle, buttons: buttons)
    }
}
