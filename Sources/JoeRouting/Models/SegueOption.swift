//
//  SegueOption.swift
//  JoeRouting
//
//  Created by Youssef Mohamed on 02/12/2026.
//

import Foundation

public enum SegueOption: Sendable {
    case push, sheet, fullScreenCover

    public var startsNewNavigationStack: Bool {
        switch self {
        case .push:
            return false
        case .sheet, .fullScreenCover:
            return true
        }
    }
}
