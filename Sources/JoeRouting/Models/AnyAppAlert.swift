//
//  AnyAppAlert.swift
//  JoeRouting
//
//  Created by Youssef Mohamed on 27/03/2026.
//

import Foundation
import SwiftUI

public struct AnyAppAlert: Identifiable, Sendable {
    public let id: String = UUID().uuidString
    public var title: String
    public var subtitle: String?
    public var buttons: @MainActor @Sendable () -> AnyView

    public init(error: Error) {
        self.init(title: "Error", subtitle: error.localizedDescription, buttons: nil)
    }

    public init(title: String, subtitle: String? = nil, buttons: (@MainActor @Sendable () -> AnyView)? = nil) {
        self.title = title
        self.subtitle = subtitle
        self.buttons = buttons ?? { AnyView(Button("OK") {}) }
    }
}
