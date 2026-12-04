//
//  AlertCoordinator.swift
//  JoeRouting
//
//  Created by Youssef Mohamed on 04/12/2026.
//

import Foundation
import Observation

@MainActor
@Observable
final class AlertCoordinator {
    var currentAlert: AnyAppAlert?
    var currentDialog: AnyAppAlert?

    private struct QueuedAlert {
        let option: AlertType
        let alert: AnyAppAlert
    }

    private var queue: [QueuedAlert] = []
    private var isTransitioningDismissal = false
    private var dismissalTask: Task<Void, Never>?
    private let dismissalCooldown: Duration

    init(dismissalCooldown: Duration = .milliseconds(350)) {
        self.dismissalCooldown = dismissalCooldown
    }

    private var isPresenting: Bool {
        currentAlert != nil || currentDialog != nil
    }

    func present(option: AlertType, alert: AnyAppAlert) {
        if isPresenting || isTransitioningDismissal {
            queue.append(QueuedAlert(option: option, alert: alert))
        } else {
            showImmediately(option: option, alert: alert)
        }
    }

    func dismissAll() {
        dismissalTask?.cancel()
        dismissalTask = nil
        queue.removeAll()

        let wasPresenting = isPresenting
        currentAlert = nil
        currentDialog = nil

        if wasPresenting {
            beginDismissalCooldown()
        } else {
            isTransitioningDismissal = false
        }
    }

    func handleSystemDismiss(for option: AlertType) {
        switch option {
        case .alert:
            guard currentAlert != nil else { return }
            currentAlert = nil
        case .confirmationDialog:
            guard currentDialog != nil else { return }
            currentDialog = nil
        }

        beginDismissalCooldown()
    }

    private func showImmediately(option: AlertType, alert: AnyAppAlert) {
        switch option {
        case .alert:
            currentAlert = alert
        case .confirmationDialog:
            currentDialog = alert
        }
    }

    private func beginDismissalCooldown() {
        dismissalTask?.cancel()
        isTransitioningDismissal = true

        let cooldown = dismissalCooldown
        dismissalTask = Task { @MainActor [weak self] in
            // Allow UIKit's UIAlertController dismissal transition to finish
            // before presenting the next queued alert or confirmation dialog.
            try? await Task.sleep(for: cooldown)
            guard !Task.isCancelled, let self else { return }
            self.isTransitioningDismissal = false
            self.dismissalTask = nil
            self.presentNextIfNeeded()
        }
    }

    private func presentNextIfNeeded() {
        guard !isPresenting, !isTransitioningDismissal, !queue.isEmpty else { return }
        let next = queue.removeFirst()
        showImmediately(option: next.option, alert: next.alert)
    }
}
