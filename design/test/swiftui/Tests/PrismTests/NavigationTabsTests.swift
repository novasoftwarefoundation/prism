#if os(iOS)
import Prism
import SwiftUI
import Testing
import UIKit

/// The navigation bar and the tabs on a phone: the tab view takes the selected item's color,
/// primary, as its tint, and the tabs draw the selected one on the primary pill. The test
/// runner has no scene to show a window in, and a window's layers leave the system's tab bar
/// out, so the tint is read where a layer shows it, in a tab's own button. With
/// `PRISM_SNAPSHOTS` set to a folder, the drawing is written there as a PNG.
struct NavigationTabsTests {
    @MainActor static var screen: some View {
        TabView {
            Tab("Home", systemImage: "house.fill") {
                VStack {
                    PrismTabs(selection: .constant("Profile")) {
                        Text("Profile").tag("Profile")
                        Text("Payouts").tag("Payouts")
                        Text("Panl").tag("Panl")
                    }
                    Button("Edit") {}
                        .padding(.top, 160)
                    Spacer()
                }
                .padding(16)
            }
            Tab("Account", systemImage: "person.crop.circle") { Color.white }
        }
        .prismNavigationBar()
    }

    /// The screen in a phone's window, as the screen shows it.
    @MainActor func draw() async throws -> UIImage {
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 393, height: 852))
        window.overrideUserInterfaceStyle = .light
        window.rootViewController = UIHostingController(rootView: Self.screen)
        window.makeKeyAndVisible()
        window.layoutIfNeeded()
        try await Task.sleep(for: .milliseconds(500))
        window.layoutIfNeeded()
        let format = UIGraphicsImageRendererFormat()
        format.scale = 3
        // sRGB, 8 bits a channel, as `count` reads it.
        format.preferredRange = .standard
        // The test runner has no scene to show the window in, so its layers, as the compare
        // screen draws them.
        return UIGraphicsImageRenderer(bounds: window.bounds, format: format).image { context in
            window.layer.render(in: context.cgContext)
        }
    }

    /// How many pixels in the rows `rows` (in points) are within `tolerance` of `color`.
    func count(_ color: UIColor, in image: UIImage, rows: Range<CGFloat>, tolerance: CGFloat = 0.1)
        -> Int
    {
        guard let cg = image.cgImage, let data = cg.dataProvider?.data,
            let bytes = CFDataGetBytePtr(data)
        else { return 0 }
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        color.getRed(&r, green: &g, blue: &b, alpha: &a)
        let scale = image.scale
        var n = 0
        for y in Int(rows.lowerBound * scale)..<min(Int(rows.upperBound * scale), cg.height) {
            for x in stride(from: 0, to: cg.width, by: 2) {
                let p = y * cg.bytesPerRow + x * cg.bitsPerPixel / 8
                // BGRA, as UIGraphicsImageRenderer draws on iOS.
                let (pb, pg, pr) = (
                    CGFloat(bytes[p]) / 255, CGFloat(bytes[p + 1]) / 255, CGFloat(bytes[p + 2]) / 255
                )
                if abs(pr - r) < tolerance && abs(pg - g) < tolerance && abs(pb - b) < tolerance {
                    n += 1
                }
            }
        }
        return n
    }

    @Test @MainActor func theTintAndTheSelectedTabArePrimary() async throws {
        let image = try await draw()
        let primary = UIColor(Prism.Colors.primary)

        #expect(
            count(primary, in: image, rows: 0..<160) > 0,
            "the selected tab is not on the primary pill")
        #expect(
            count(primary, in: image, rows: 160..<700) > 0,
            "the tab view's tint is not primary")

        if let folder = ProcessInfo.processInfo.environment["PRISM_SNAPSHOTS"] {
            let png = try #require(image.pngData())
            try png.write(to: URL(fileURLWithPath: folder).appending(path: "navigation-tabs-ios.png"))
        }
    }
}
#endif
