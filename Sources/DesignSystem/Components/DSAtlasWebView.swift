import SwiftUI
import WebKit

public struct DSAtlasWebView: View {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.theme) private var theme
    @State private var reported: CGFloat = 0
    @State private var playback = Playback.ready
    @State private var plays = 0

    private let json: String
    private let playLabel: LocalizedStringKey
    private let replayLabel: LocalizedStringKey

    public init(json: String, playLabel: LocalizedStringKey, replayLabel: LocalizedStringKey) {
        self.json = json
        self.playLabel = playLabel
        self.replayLabel = replayLabel
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: Metrics.buttonGap) {
            AtlasWebHost(json: json, dark: colorScheme == .dark, plays: plays,
                         onHeight: { reported = $0 }, onEnded: { playback = .ended })
                .frame(maxWidth: .infinity)
                .frame(height: Metrics.height(reported: reported))
                .clipShape(RoundedRectangle(cornerRadius: Metrics.radius(theme: theme)))
            DSButton(playback.showsReplay ? replayLabel : playLabel, action: play)
                .icon(.play)
                .buttonStyle(.outlined)
                .buttonSize(.small)
        }
    }

    private func play() {
        plays += 1
        playback = .playing
    }

    public enum Playback: Equatable, Sendable {
        case ready, playing, ended

        public var showsReplay: Bool { self != .ready }
    }

    public enum Metrics {
        public static let buttonGap = SpacingTokens.shared.md

        public static func radius(theme: ThemeConfiguration) -> CGFloat { theme.radius.xl }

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

        public static let playScript = "window.atlas && window.atlas.play(0);"

        public static func bootstrap(json: String, dark: Bool) -> String {
            let style = dark ? "darkRounded" : "lightRounded"
            return "document.documentElement.dataset.brand = \"coralCamo\"; "
                + "document.documentElement.dataset.style = \"\(style)\"; "
                + "document.documentElement.style.setProperty(\"--at-bg\", \"var(--surface-inset)\"); "
                + "window.ATLAS_EMBED = true; "
                + "window.ATLAS = \(json);"
        }
    }
}
