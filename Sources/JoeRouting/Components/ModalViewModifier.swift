//
//  ModalViewModifier.swift
//  JoeRouting
//
//  Created by Youssef Mohamed on 02/12/2026.
//

import SwiftUI

public struct ModalSupportView<Content: View>: View {
    @Binding public var showModal: Bool
    @ViewBuilder public var modalContent: Content

    public init(showModal: Binding<Bool>, @ViewBuilder modalContent: () -> Content) {
        self._showModal = showModal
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

public extension View {
    func showModal<Content: View>(
        isPresented: Binding<Bool>,
        transition: AnyTransition = .slide,
        @ViewBuilder content: @escaping () -> Content
    ) -> some View {
        self
            .overlay {
                ModalSupportView(showModal: isPresented) {
                    content()
                        .transition(transition)
                }
            }
    }

    func modalViewModifier(modal: Binding<AnyDestination?>) -> some View {
        self
            .showModal(isPresented: Binding(ifNotNil: modal), transition: .move(edge: .bottom)) {
                ZStack {
                    if let value = modal.wrappedValue {
                        value.view
                    }
                }
            }
    }
}
