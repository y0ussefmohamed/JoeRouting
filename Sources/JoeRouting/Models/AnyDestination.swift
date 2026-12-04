//
//  AnyDestination.swift
//  JoeRouting
//
//  Created by Youssef Mohamed on 02/12/2026.
//

import SwiftUI

@MainActor
public struct AnyDestination: Identifiable, Hashable, Sendable {
    public let id = UUID().uuidString
    public var view: AnyView
    public var onDismiss: (@MainActor () -> Void)?

    public init<T: View>(destinationView: T, onDismiss: (@MainActor () -> Void)? = nil) {
        self.view = AnyView(destinationView)
        self.onDismiss = onDismiss
    }

    nonisolated public func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }

    nonisolated public static func == (lhs: AnyDestination, rhs: AnyDestination) -> Bool {
        lhs.id == rhs.id
    }
}
