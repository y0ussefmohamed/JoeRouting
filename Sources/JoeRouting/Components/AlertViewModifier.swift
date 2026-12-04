//
//  AlertViewModifier.swift
//  JoeRouting
//
//  Created by Youssef Mohamed on 02/12/2026.
//

import SwiftUI

public extension View {
    func showCustomAlert(type: AlertType = .alert, alert: Binding<AnyAppAlert?>) -> some View {
        let alertBinding = Binding<AnyAppAlert?>(
            get: { type == .alert ? alert.wrappedValue : nil },
            set: { if $0 == nil && type == .alert { alert.wrappedValue = nil } }
        )
        let dialogBinding = Binding<AnyAppAlert?>(
            get: { type == .confirmationDialog ? alert.wrappedValue : nil },
            set: { if $0 == nil && type == .confirmationDialog { alert.wrappedValue = nil } }
        )

        return self.showCustomAlerts(alert: alertBinding, dialog: dialogBinding)
    }

    func showCustomAlerts(alert: Binding<AnyAppAlert?>, dialog: Binding<AnyAppAlert?>) -> some View {
        let dialogTitle = dialog.wrappedValue?.title ?? ""

        return self
            .alert(alert.wrappedValue?.title ?? "", isPresented: Binding(ifNotNil: alert)) {
                alert.wrappedValue?.buttons()
            } message: {
                if let subtitle = alert.wrappedValue?.subtitle {
                    Text(subtitle)
                }
            }
            .confirmationDialog(
                dialogTitle,
                isPresented: Binding(ifNotNil: dialog),
                titleVisibility: dialogTitle.isEmpty ? .hidden : .visible
            ) {
                dialog.wrappedValue?.buttons()
            } message: {
                if let subtitle = dialog.wrappedValue?.subtitle {
                    Text(subtitle)
                }
            }
    }
}
