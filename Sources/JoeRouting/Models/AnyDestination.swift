//
//  AnyDestination.swift
//  JoeRouting
//
//  Created by Youssef Mohamed on 02/12/2026.
//

import SwiftUI

@MainActor
public struct AnyDestination: Hashable, Sendable {
    public let id = UUID().uuidString
    public var view: AnyView

    public init<T: View>(destinationView: T) {
        self.view = AnyView(destinationView)
    }

    nonisolated public func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }

    nonisolated public static func == (lhs: AnyDestination, rhs: AnyDestination) -> Bool {
        lhs.id == rhs.id
    }
}
