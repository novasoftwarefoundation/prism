#if os(iOS)
import Prism
import SwiftUI
import Testing
import UIKit

/// A field gives VoiceOver its label on its control, before the control's own label
/// (`prismFieldControl()`), so the label is no stop of its own; the error message stays one,
/// and a text field's prefix keeps its own name (Flux 10557890343).
///
/// This checks SwiftUI's elements around the control, and a select's, which is SwiftUI's. The control's own name can't be read in the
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

    @Test @MainActor func theErrorMessageStaysAStop() async throws {
        let stops = try await stops(
            of: PrismField(
                invalid: true, label: Text("Email"), errorMessage: Text("Enter a valid email address")
            ) {
                TextField("", text: .constant("someone@")).prismTextField(invalid: true)
            })
        #expect(stops == ["Enter a valid email address"], "VoiceOver stops at \(stops)")
    }

    @Test @MainActor func aSelectIsReadWithTheLabelAndItsChoice() async throws {
        let stops = try await stops(
            of: PrismField(label: Text("Language")) {
                PrismSelect { Button("English") {} } label: { Text("Nederlands") }
            })
        #expect(stops == ["Language, Nederlands"], "VoiceOver stops at \(stops)")
    }

    @Test @MainActor func aPrefixKeepsItsOwnName() async throws {
        let stops = try await stops(
            of: PrismField(label: Text("Amount")) {
                TextField("", text: .constant("100")).prismTextField { Text("€") }
            })
        #expect(stops == ["€"], "VoiceOver stops at \(stops)")
    }

    @Test @MainActor func aSelectAsAPrefixIsNoControlOfTheField() async throws {
        let stops = try await stops(
            of: PrismField(label: Text("Amount")) {
                TextField("", text: .constant("100")).prismTextField {
                    PrismSelect { Button("USD") {} } label: { Text("EUR") }
                }
            })
        #expect(stops == ["EUR"], "VoiceOver stops at \(stops)")
    }

    @Test @MainActor func aControlOfTheAppsOwnKeepsTheLabelAsAStop() async throws {
        let stops = try await stops(
            of: PrismField(label: Text("Email")) { Text("Not a control") })
        #expect(stops == ["Email", "Not a control"], "VoiceOver stops at \(stops)")
    }
}
#endif
