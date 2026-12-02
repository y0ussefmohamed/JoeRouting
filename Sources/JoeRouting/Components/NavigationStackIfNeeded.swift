//
//  NavigationStackIfNeeded.swift
//  JoeRouting
//
//  Created by Youssef Mohamed on 02/12/2026.
//

import SwiftUI

public struct NavigationStackIfNeeded<Content: View>: View {
    public var isOrigin: Bool
    @Binding public var path: [AnyDestination]
    @ViewBuilder public var content: Content

    public init(isOrigin: Bool, path: Binding<[AnyDestination]>, @ViewBuilder content: () -> Content) {
        self.isOrigin = isOrigin
        self._path = path
        self.content = content()
    }

    public var body: some View {
        if isOrigin {
            NavigationStack(path: $path) {
                VStack {
                    content
                }
                .navigationDestination(for: AnyDestination.self) { destination in
                    destination.view
                }
            }
        } else {
            content
        }
    }
}
