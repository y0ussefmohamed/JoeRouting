import SwiftUI
import Testing
import JoeRouting

@Test func segueOptionStartsNewNavigationStack() {
    #expect(!SegueOption.push.startsNewNavigationStack)
    #expect(SegueOption.sheet.startsNewNavigationStack)
    #expect(SegueOption.fullScreenCover.startsNewNavigationStack)
}

@Test func anyAppAlertInitializers() {
    let alert = AnyAppAlert(title: "Hello", subtitle: "World")
    #expect(alert.title == "Hello")
    #expect(alert.subtitle == "World")

    struct SampleError: LocalizedError {
        var errorDescription: String? { "Something failed" }
    }
    let errorAlert = AnyAppAlert(error: SampleError())
    #expect(errorAlert.title == "Error")
    #expect(errorAlert.subtitle == "Something failed")
}

@Test @MainActor func publicRoutingSurfaceCompiles() {
    let destination = AnyDestination(destinationView: Text("Hi"))
    #expect(!destination.id.isEmpty)

    let router: any Router = MockRouter()
    router.showAlert(title: "Test")
    router.showAlert(.confirmationDialog, title: "Confirm", subtitle: "Sure?") {
        Button("Yes") {}
    }

    _ = RouterView { _ in
        Text("Root").asAnyView()
    }
}
