//
//  SheetViewModifier.swift
//  JoeRouting
//
//  Created by Youssef Mohamed on 02/12/2026.
//

import SwiftUI

public extension View {
    func sheetViewModifier(screen: Binding<AnyDestination?>, onDismiss: (@MainActor () -> Void)? = nil) -> some View {
        self
            .sheet(item: screen, onDismiss: onDismiss) { destination in
                destination.view
            }
    }

    @ViewBuilder
    func fullScreenCoverViewModifier(screen: Binding<AnyDestination?>, onDismiss: (@MainActor () -> Void)? = nil) -> some View {
        #if os(macOS)
        self.sheetViewModifier(screen: screen, onDismiss: onDismiss)
        #else
        self
            .fullScreenCover(item: screen, onDismiss: onDismiss) { destination in
                destination.view
            }
        #endif
    }
}
