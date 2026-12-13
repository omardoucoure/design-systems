import SwiftUI
import WebKit

final class AtlasWebCoordinator: NSObject, WKScriptMessageHandler {
    var onHeight: (CGFloat) -> Void
    var onEnded: () -> Void
    var onReady: () -> Void = {}
    var loaded: (json: String, dark: Bool)?
    var played = 0

    init(onHeight: @escaping (CGFloat) -> Void, onEnded: @escaping () -> Void) {
        self.onHeight = onHeight
        self.onEnded = onEnded
    }

    func userContentController(_ controller: WKUserContentController, didReceive message: WKScriptMessage) {
        if message.name == "atlasState" {
            let ready = message.body as? String == "ready"
            DispatchQueue.main.async { ready ? self.onReady() : self.onEnded() }
            return
        }
        guard let size = message.body as? [String: Any],
              let height = (size["height"] as? NSNumber)?.doubleValue else { return }
        DispatchQueue.main.async { self.onHeight(CGFloat(height)) }
    }

    func makeWebView() -> WKWebView {
        let configuration = WKWebViewConfiguration()
        configuration.userContentController.add(self, name: "atlasSize")
        configuration.userContentController.add(self, name: "atlasState")
        let web = WKWebView(frame: .zero, configuration: configuration)
        #if os(macOS)
        web.setValue(false, forKey: "drawsBackground")
        #else
        web.isOpaque = false
        web.backgroundColor = .clear
        web.scrollView.isScrollEnabled = false
        web.scrollView.backgroundColor = .clear
        #endif
        return web
    }

    func update(_ web: WKWebView, json: String, dark: Bool, plays: Int) {
        if plays != played {
            played = plays
            web.evaluateJavaScript(DSAtlasWebView.Engine.playScript)
        }
        guard loaded?.json != json || loaded?.dark != dark else { return }
        loaded = (json, dark)
        let controller = web.configuration.userContentController
        controller.removeAllUserScripts()
        controller.addUserScript(WKUserScript(source: DSAtlasWebView.Engine.bootstrap(json: json, dark: dark),
                                              injectionTime: .atDocumentStart, forMainFrameOnly: true))
        web.loadFileURL(DSAtlasWebView.Engine.page, allowingReadAccessTo: DSAtlasWebView.Engine.directory)
    }

    static let warm: WKWebView = {
        let web = WKWebView(frame: .zero)
        web.loadFileURL(DSAtlasWebView.Engine.page, allowingReadAccessTo: DSAtlasWebView.Engine.directory)
        return web
    }()

    static func dismantle(_ web: WKWebView) {
        web.configuration.userContentController.removeScriptMessageHandler(forName: "atlasSize")
        web.configuration.userContentController.removeScriptMessageHandler(forName: "atlasState")
    }
}

#if os(macOS)
struct AtlasWebHost: NSViewRepresentable {
    let json: String
    let dark: Bool
    let plays: Int
    let onHeight: (CGFloat) -> Void
    let onEnded: () -> Void
    let onReady: () -> Void

    func makeCoordinator() -> AtlasWebCoordinator { AtlasWebCoordinator(onHeight: onHeight, onEnded: onEnded) }

    func makeNSView(context: Context) -> WKWebView { context.coordinator.makeWebView() }

    func updateNSView(_ web: WKWebView, context: Context) {
        context.coordinator.onHeight = onHeight
        context.coordinator.onEnded = onEnded
        context.coordinator.onReady = onReady
        context.coordinator.update(web, json: json, dark: dark, plays: plays)
    }

    static func dismantleNSView(_ web: WKWebView, coordinator: AtlasWebCoordinator) {
        AtlasWebCoordinator.dismantle(web)
    }
}
#else
struct AtlasWebHost: UIViewRepresentable {
    let json: String
    let dark: Bool
    let plays: Int
    let onHeight: (CGFloat) -> Void
    let onEnded: () -> Void
    let onReady: () -> Void

    func makeCoordinator() -> AtlasWebCoordinator { AtlasWebCoordinator(onHeight: onHeight, onEnded: onEnded) }

    func makeUIView(context: Context) -> WKWebView { context.coordinator.makeWebView() }

    func updateUIView(_ web: WKWebView, context: Context) {
        context.coordinator.onHeight = onHeight
        context.coordinator.onEnded = onEnded
        context.coordinator.onReady = onReady
        context.coordinator.update(web, json: json, dark: dark, plays: plays)
    }

    static func dismantleUIView(_ web: WKWebView, coordinator: AtlasWebCoordinator) {
        AtlasWebCoordinator.dismantle(web)
    }
}
#endif
