//
//  Binding+EXT.swift
//  JoeRouting
//
//  Created by Youssef Mohamed on 02/12/2026.
//

import SwiftUI

public extension Binding where Value == Bool {
    init<T: Sendable>(ifNotNil value: Binding<T?>) {
        self.init {
            value.wrappedValue != nil
        } set: { newValue in
            if !newValue {
                value.wrappedValue = nil
            }
        }
    }
}
