#if os(iOS)
import Prism
import SwiftUI
import Testing
import UIKit

/// A field gives VoiceOver its label and, while it is invalid, its error message on its control
/// (`accessibilityLabel`), so they are no stops of their own then; a message on a valid field
/// stays one (Flux 10557890343).
///
/// This checks the stops the field leaves out. The control's own name can't be read in the
/// test's process: UIKit's text field exposes its accessibility only with UIKit's
/// accessibility bundle loaded, as VoiceOver or a UI test loads it. That part is checked with
/// VoiceOver.
struct FieldAccessibilityTests {
    /// The labels of SwiftUI's accessibility elements around the control, in the window's order.
    @MainActor private func stops(of view: some View) async throws -> [String] {
        // SwiftUI builds its accessibility elements only while assistive technology is on.
        if let handle = dlopen("/usr/lib/libAccessibility.dylib", RTLD_NOW),
            let symbol = dlsym(handle, "_AXSApplicationAccessibilitySetEnabled")
        {
            unsafeBitCast(symbol, to: (@convention(c) (Bool) -> Void).self)(true)
        }
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 390, height: 844))
        window.rootViewController = UIHostingController(rootView: view.padding(16))
        window.makeKeyAndVisible()
        window.layoutIfNeeded()
        try await Task.sleep(for: .milliseconds(200))
        window.layoutIfNeeded()
        let elements = window.rootViewController!.view.accessibilityElements as? [NSObject] ?? []
        return elements.filter(\.isAccessibilityElement).compactMap(\.accessibilityLabel)
    }

    @Test @MainActor func theLabelIsNoStopOfItsOwn() async throws {
        let stops = try await stops(
            of: PrismField(label: Text("Email")) {
                TextField("", text: .constant("someone@example.org")).prismTextField()
            })
        #expect(stops.isEmpty, "VoiceOver stops at \(stops)")
    }

    @Test @MainActor func anInvalidFieldsMessageIsNoStopOfItsOwn() async throws {
        let stops = try await stops(
            of: PrismField(
                invalid: true, label: Text("Email"), errorMessage: Text("Enter a valid email address")
            ) {
                TextField("", text: .constant("someone@")).prismTextField(invalid: true)
            })
        #expect(stops.isEmpty, "VoiceOver stops at \(stops)")
    }

    @Test @MainActor func aValidFieldsMessageStaysAStop() async throws {
        let stops = try await stops(
            of: PrismField(label: Text("Email"), errorMessage: Text("We send a code to it")) {
                TextField("", text: .constant("")).prismTextField()
            })
        #expect(stops == ["We send a code to it"], "VoiceOver stops at \(stops)")
    }
}
#endif
