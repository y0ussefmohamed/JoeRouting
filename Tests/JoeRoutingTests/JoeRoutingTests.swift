import SwiftUI
import Testing
@testable import JoeRouting

@Test func segueOptionStartsNewNavigationStack() {
    #expect(!SegueOption.push.startsNewNavigationStack)
    #expect(SegueOption.sheet.startsNewNavigationStack)
    #expect(SegueOption.fullScreenCover.startsNewNavigationStack)
}

@Test func anyAppAlertInitializersAndIdentity() {
    let alert1 = AnyAppAlert(title: "Hello", subtitle: "World")
    let alert2 = AnyAppAlert(title: "Hello", subtitle: "World")
    #expect(alert1.title == "Hello")
    #expect(alert1.subtitle == "World")
    #expect(alert1.id != alert2.id)

    struct SampleError: LocalizedError {
        var errorDescription: String? { "Something failed" }
    }
    let errorAlert = AnyAppAlert(error: SampleError())
    #expect(errorAlert.title == "Error")
    #expect(errorAlert.subtitle == "Something failed")
}

@Test @MainActor func anyDestinationIdentityAndOnDismiss() {
    var dismissed = false
    let destination = AnyDestination(destinationView: Text("Hi")) {
        dismissed = true
    }
    #expect(!destination.id.isEmpty)
    destination.onDismiss?()
    #expect(dismissed)
}

@Test @MainActor func publicRoutingSurfaceCompiles() {
    let destination = AnyDestination(destinationView: Text("Hi"))
    #expect(!destination.id.isEmpty)

    let router: any Router = MockRouter()
    router.showScreen(segueOption: .sheet) { _ in
        Text("Sheet")
    }
    router.showScreen(segueOption: .fullScreenCover, onDismiss: {}) { _ in
        Text("Cover")
    }
    router.showAlert(title: "Test")
    router.showAlert(.confirmationDialog, title: "Confirm", subtitle: "Sure?") {
        Button("Yes") {}
    }

    _ = RouterView { _ in
        Text("Root").asAnyView()
    }
}

@Test @MainActor func alertCoordinatorChainsAlertsAcrossDismissalCooldown() async throws {
    let coordinator = AlertCoordinator(dismissalCooldown: .milliseconds(30))

    // 1. First alert shows immediately.
    coordinator.present(option: .alert, alert: AnyAppAlert(title: "Delete Account?"))
    #expect(coordinator.currentAlert?.title == "Delete Account?")
    #expect(coordinator.currentDialog == nil)

    // 2. System dismisses first alert, and error alert arrives 2ms later during cooldown.
    coordinator.handleSystemDismiss(for: .alert)
    #expect(coordinator.currentAlert == nil)

    coordinator.present(option: .alert, alert: AnyAppAlert(title: "Error", subtitle: "Not signed in"))
    #expect(coordinator.currentAlert == nil)

    // 3. After cooldown settles, queued error alert presents automatically.
    try await Task.sleep(for: .milliseconds(60))
    #expect(coordinator.currentAlert?.title == "Error")
    #expect(coordinator.currentAlert?.subtitle == "Not signed in")
}

@Test @MainActor func alertCoordinatorChainsConfirmationDialogIntoAlert() async throws {
    let coordinator = AlertCoordinator(dismissalCooldown: .milliseconds(30))

    // 1. Confirmation dialog shows immediately.
    coordinator.present(option: .confirmationDialog, alert: AnyAppAlert(title: "What would you like to do?"))
    #expect(coordinator.currentDialog?.title == "What would you like to do?")
    #expect(coordinator.currentAlert == nil)

    // 2. Action queues an alert synchronously before dialog finishes dismissing.
    coordinator.present(option: .alert, alert: AnyAppAlert(title: "Report Submitted"))
    #expect(coordinator.currentAlert == nil)
    #expect(coordinator.currentDialog?.title == "What would you like to do?")

    // 3. System dismisses confirmation dialog; queued alert appears after cooldown.
    coordinator.handleSystemDismiss(for: .confirmationDialog)
    #expect(coordinator.currentDialog == nil)
    #expect(coordinator.currentAlert == nil)

    try await Task.sleep(for: .milliseconds(60))
    #expect(coordinator.currentAlert?.title == "Report Submitted")
    #expect(coordinator.currentDialog == nil)
}

@Test @MainActor func alertCoordinatorDismissAllClearsActiveAndQueued() async throws {
    let coordinator = AlertCoordinator(dismissalCooldown: .milliseconds(30))
    coordinator.present(option: .alert, alert: AnyAppAlert(title: "First"))
    coordinator.present(option: .alert, alert: AnyAppAlert(title: "Second"))

    coordinator.dismissAll()
    #expect(coordinator.currentAlert == nil)
    #expect(coordinator.currentDialog == nil)

    try await Task.sleep(for: .milliseconds(60))
    #expect(coordinator.currentAlert == nil)
    #expect(coordinator.currentDialog == nil)
}
