//
//  ModalViewModifier.swift
//  JoeRouting
//
//  Created by Youssef Mohamed on 02/12/2026.
//

import SwiftUI

public struct ModalSupportView<Content: View>: View {
    @Binding public var showModal: Bool
    public var backdropAccessibilityIdentifier: String
    @ViewBuilder public var modalContent: Content

    public init(
        showModal: Binding<Bool>,
        backdropAccessibilityIdentifier: String = "modal.backdrop",
        @ViewBuilder modalContent: () -> Content
    ) {
        self._showModal = showModal
        self.backdropAccessibilityIdentifier = backdropAccessibilityIdentifier
        self.modalContent = modalContent()
    }

    public var body: some View {
        ZStack {
            if showModal {
                Color.black.opacity(0.6).ignoresSafeArea()
                    .transition(AnyTransition.opacity.animation(.easeInOut))
                    .onTapGesture {
                        showModal = false
                    }
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel("Dismiss modal")
                    .accessibilityAddTraits(.isButton)
                    .accessibilityAction {
                        showModal = false
                    }
                    .accessibilityIdentifier(backdropAccessibilityIdentifier)
                    .zIndex(1)

                modalContent
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .zIndex(2)
            }
        }
        .zIndex(999)
        .animation(.smooth, value: showModal)
    }
}

private struct DestinationModalViewModifier: ViewModifier {
    @Binding var modal: AnyDestination?
    var transition: AnyTransition
    var backdropAccessibilityIdentifier: String

    @State private var displayedModal: AnyDestination?

    func body(content: Content) -> some View {
        content
            .showModal(
                isPresented: Binding(ifNotNil: $modal),
                transition: transition,
                backdropAccessibilityIdentifier: backdropAccessibilityIdentifier
            ) {
                if let activeModal = modal ?? displayedModal {
                    activeModal.view
                }
            }
            .onChange(of: modal, initial: true) { _, newValue in
                if let newValue {
                    displayedModal = newValue
                }
            }
            .task(id: modal?.id) {
                guard modal == nil else { return }
                try? await Task.sleep(for: .milliseconds(500))
                guard !Task.isCancelled, modal == nil else { return }
                displayedModal = nil
            }
    }
}

public extension View {
    func showModal<Content: View>(
        isPresented: Binding<Bool>,
        transition: AnyTransition = .slide,
        backdropAccessibilityIdentifier: String = "modal.backdrop",
        @ViewBuilder content: @escaping () -> Content
    ) -> some View {
        self
            .overlay {
                ModalSupportView(
                    showModal: isPresented,
                    backdropAccessibilityIdentifier: backdropAccessibilityIdentifier
                ) {
                    content()
                        .transition(transition)
                }
            }
    }

    func modalViewModifier(
        modal: Binding<AnyDestination?>,
        transition: AnyTransition = .move(edge: .bottom),
        backdropAccessibilityIdentifier: String = "modal.backdrop"
    ) -> some View {
        modifier(
            DestinationModalViewModifier(
                modal: modal,
                transition: transition,
                backdropAccessibilityIdentifier: backdropAccessibilityIdentifier
            )
        )
    }
}
