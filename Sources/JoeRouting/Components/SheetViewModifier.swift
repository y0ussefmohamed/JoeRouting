//
//  SheetViewModifier.swift
//  JoeRouting
//
//  Created by Youssef Mohamed on 02/12/2026.
//

import SwiftUI

public extension View {
    func sheetViewModifier(screen: Binding<AnyDestination?>) -> some View {
        self
            .sheet(isPresented: Binding(ifNotNil: screen)) {
                ZStack {
                    if let value = screen.wrappedValue {
                        value.view
                    }
                }
            }
    }

    @ViewBuilder
    func fullScreenCoverViewModifier(screen: Binding<AnyDestination?>) -> some View {
        #if os(macOS)
        self.sheetViewModifier(screen: screen)
        #else
        self
            .fullScreenCover(isPresented: Binding(ifNotNil: screen)) {
                ZStack {
                    if let value = screen.wrappedValue {
                        value.view
                    }
                }
            }
        #endif
    }
}
