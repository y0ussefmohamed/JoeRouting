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
    @State private var fullScreenCoverScreen: AnyDestination?
    @State private var alert: AnyAppAlert?
    @State private var alertOption: AlertType = .alert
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
        NavigationStackIfNeeded(isOrigin: isOrigin, path: $path) {
            content(self)
                .sheetViewModifier(screen: $sheetScreen)
                .fullScreenCoverViewModifier(screen: $fullScreenCoverScreen)
                .showCustomAlert(type: alertOption, alert: $alert)
        }
        .modalViewModifier(modal: $modal)
        .environment(\.router, self)
    }

    public func showScreen<T: View>(segueOption: SegueOption, @ViewBuilder destinationView: @escaping (any Router) -> T) {
        let isNewOrigin = segueOption.startsNewNavigationStack

        let screenView = RouterView<T>(
            isOrigin: isNewOrigin,
            screenStack: isNewOrigin ? nil : (isOrigin ? $path : $screenStack)
        ) { newRouter in
            destinationView(newRouter)
        }

        let destination = AnyDestination(destinationView: screenView)

        switch segueOption {
        case .push:
            if isOrigin {
                path.append(destination)
            } else {
                screenStack.append(destination)
            }
        case .sheet:
            sheetScreen = destination
        case .fullScreenCover:
            fullScreenCoverScreen = destination
        }
    }

    public func dismissScreen() {
        dismiss()
    }

    public func showAlert<T: View & SendableMetatype>(_ option: AlertType, title: String, subtitle: String?, @ViewBuilder buttons: @escaping @MainActor @Sendable () -> T) {
        self.alertOption = option
        self.alert = AnyAppAlert(title: title, subtitle: subtitle, buttons: {
            AnyView(buttons())
        })
    }

    public func dismissAlert() {
        alert = nil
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
