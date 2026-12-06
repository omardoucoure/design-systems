import SwiftUI
import WebKit

public struct DSAtlasWebView: View {
    @Environment(\.colorScheme) private var colorScheme
    @State private var reported: CGFloat = 0

    private let json: String

    public init(json: String) {
        self.json = json
    }

    public var body: some View {
        AtlasWebHost(json: json, dark: colorScheme == .dark) { reported = $0 }
            .frame(maxWidth: .infinity)
            .frame(height: Metrics.height(reported: reported))
    }

    public enum Metrics {
        public static func height(reported: CGFloat) -> CGFloat {
            max(reported, 0)
        }
    }

    public enum Engine {
        public static let skillFiles = ["atlas.css", "atlas.js", "atlas-route.js", "atlas-text.js", "atlas-fit.js"]
        public static let files = skillFiles + ["index.html", "host.js", "tokens.css", "code-tokens.css",
                                                "fonts/DMSans-Regular.ttf", "fonts/DMSans-Medium.ttf", "fonts/DMSans-SemiBold.ttf"]

        public static var directory: URL {
            Bundle.module.resourceURL!.appendingPathComponent("Atlas")
        }

        public static var page: URL {
            directory.appendingPathComponent("index.html")
        }

        public static func bootstrap(json: String, dark: Bool) -> String {
            let style = dark ? "darkRounded" : "lightRounded"
            return "document.documentElement.dataset.brand = \"coralCamo\"; "
                + "document.documentElement.dataset.style = \"\(style)\"; "
                + "window.ATLAS_EMBED = true; "
                + "window.ATLAS = \(json);"
        }
    }
}
