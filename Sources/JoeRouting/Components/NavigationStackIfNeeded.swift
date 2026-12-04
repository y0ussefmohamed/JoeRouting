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
                content
                    .navigationDestination(for: AnyDestination.self) { destination in
                        destination.view
                    }
            }
            .onChange(of: path) { oldPath, newPath in
                let remainingIds = Set(newPath.map(\.id))
                for removed in oldPath.reversed() where !remainingIds.contains(removed.id) {
                    removed.onDismiss?()
                }
            }
        } else {
            content
        }
    }
}
