//
//  RouterView.swift
//  JoeRouting
//
//  Created by Youssef Mohamed on 02/12/2026.
//

import SwiftUI

public struct RouterView<Content: View>: View, Router {
    @Environment(\.dismiss) private var dismiss

    @State private var path: [AnyDestination] = []

    @State private var sheetScreen: AnyDestination?
    @State private var sheetOnDismiss: (@MainActor () -> Void)?
    @State private var fullScreenCoverScreen: AnyDestination?
    @State private var fullScreenCoverOnDismiss: (@MainActor () -> Void)?
    @State private var alertCoordinator = AlertCoordinator()
    @State private var modal: AnyDestination?

    public var isOrigin: Bool = true
    @Binding public var screenStack: [AnyDestination]

    @ViewBuilder public var content: (any Router) -> Content

    public init(
        isOrigin: Bool = true,
        screenStack: Binding<[AnyDestination]>? = nil,
        @ViewBuilder content: @escaping (any Router) -> Content
    ) {
        self.isOrigin = isOrigin
        self._screenStack = screenStack ?? .constant([])
        self.content = content
    }

    public var body: some View {
        let alertBinding = Binding<AnyAppAlert?>(
            get: { alertCoordinator.currentAlert },
            set: { newValue in
                if newValue == nil {
                    alertCoordinator.handleSystemDismiss(for: .alert)
                }
            }
        )
        let dialogBinding = Binding<AnyAppAlert?>(
            get: { alertCoordinator.currentDialog },
            set: { newValue in
                if newValue == nil {
                    alertCoordinator.handleSystemDismiss(for: .confirmationDialog)
                }
            }
        )

        NavigationStackIfNeeded(isOrigin: isOrigin, path: $path) {
            content(self)
                .sheetViewModifier(screen: $sheetScreen) {
                    let callback = sheetOnDismiss
                    sheetOnDismiss = nil
                    callback?()
                }
                .fullScreenCoverViewModifier(screen: $fullScreenCoverScreen) {
                    let callback = fullScreenCoverOnDismiss
                    fullScreenCoverOnDismiss = nil
                    callback?()
                }
                .showCustomAlerts(alert: alertBinding, dialog: dialogBinding)
        }
        .modalViewModifier(modal: $modal)
        .environment(\.router, self)
    }

    public func showScreen<T: View>(
        segueOption: SegueOption,
        onDismiss: (@MainActor () -> Void)? = nil,
        @ViewBuilder destinationView: @escaping (any Router) -> T
    ) {
        let isNewOrigin = segueOption.startsNewNavigationStack

        let screenView = RouterView<T>(
            isOrigin: isNewOrigin,
            screenStack: isNewOrigin ? nil : (isOrigin ? $path : $screenStack)
        ) { newRouter in
            destinationView(newRouter)
        }

        switch segueOption {
        case .push:
            let destination = AnyDestination(destinationView: screenView, onDismiss: onDismiss)
            if isOrigin {
                path.append(destination)
            } else {
                screenStack.append(destination)
            }
        case .sheet:
            let destination = AnyDestination(destinationView: screenView)
            sheetOnDismiss = onDismiss
            sheetScreen = destination
        case .fullScreenCover:
            let destination = AnyDestination(destinationView: screenView)
            fullScreenCoverOnDismiss = onDismiss
            fullScreenCoverScreen = destination
        }
    }

    public func dismissScreen() {
        dismiss()
    }

    public func showAlert<T: View & SendableMetatype>(_ option: AlertType, title: String, subtitle: String?, @ViewBuilder buttons: @escaping @MainActor @Sendable () -> T) {
        let appAlert = AnyAppAlert(title: title, subtitle: subtitle, buttons: {
            AnyView(buttons())
        })
        alertCoordinator.present(option: option, alert: appAlert)
    }

    public func dismissAlert() {
        alertCoordinator.dismissAll()
    }

    public func showModal<T: View>(@ViewBuilder destination: @escaping () -> T) {
        self.modal = AnyDestination(destinationView: destination())
    }

    public func dismissModal() {
        modal = nil
    }
}

private struct InitialView: View {
    @Environment(\.router) private var router

    var body: some View {
        VStack(spacing: 12) {
            Button("Click Push") {
                router.showScreen(segueOption: .push) { _ in
                    InitialView()
                }
            }
            .buttonStyle(.borderedProminent)

            Button("Click Sheet") {
                router.showScreen(segueOption: .sheet) { _ in
                    InitialView()
                }
            }
            .buttonStyle(.borderedProminent)
            .tint(.orange)

            Button("Click Full Screen Cover") {
                router.showScreen(segueOption: .fullScreenCover) { _ in
                    InitialView()
                }
            }
            .buttonStyle(.borderedProminent)
            .tint(.green)

            Button("Click Alert") {
                router.showAlert(title: "Title", subtitle: "Subtitle") {
                    Button("Cancel", role: .cancel) {}
                    Button("Confirm") {
                        print("Confirmed")
                    }
                }
            }
            .buttonStyle(.borderedProminent)
            .tint(.purple)

            Button("Click Modal") {
                router.showModal {
                    VStack(spacing: 16) {
                        Text("Custom Modal")
                            .font(.headline)

                        Button("Dismiss Modal") {
                            router.dismissModal()
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(.red)
                    }
                    .padding(24)
                    .background(.regularMaterial)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    .padding(40)
                }
            }
            .buttonStyle(.borderedProminent)
            .tint(.cyan)

            Button("Dismiss") {
                router.dismissScreen()
            }
            .buttonStyle(.borderedProminent)
            .tint(.blue)
        }
        .padding()
    }
}

#Preview {
    RouterView { _ in
        InitialView()
    }
}
