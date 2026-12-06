import SwiftUI
import WebKit

public struct DSAtlasWebView: View {
    @Environment(\.colorScheme) private var colorScheme
    @State private var board = CGSize.zero
    @State private var width: CGFloat = 0

    private let json: String

    public init(json: String) {
        self.json = json
    }

    public var body: some View {
        AtlasWebHost(json: json, dark: colorScheme == .dark, zoom: zoom) { board = $0 }
            .frame(height: Metrics.height(boardHeight: board.height, zoom: zoom))
            .frame(maxWidth: .infinity)
            .background(
                GeometryReader { geo in
                    Color.clear
                        .onAppear { width = geo.size.width }
                        .onChange(of: geo.size.width) { newWidth in width = newWidth }
                }
            )
    }

    private var zoom: CGFloat {
        Metrics.zoom(boardWidth: board.width, available: width)
    }

    public enum Metrics {
        public static func zoom(boardWidth: CGFloat, available: CGFloat) -> CGFloat {
            guard boardWidth > 0, available > 0 else { return 1 }
            return min(1, available / boardWidth)
        }

        public static func height(boardHeight: CGFloat, zoom: CGFloat) -> CGFloat {
            boardHeight * zoom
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
                + "window.ATLAS = \(json);"
        }
    }
}
