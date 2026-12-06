import SwiftUI
import WebKit

final class AtlasWebCoordinator: NSObject, WKScriptMessageHandler {
    var onHeight: (CGFloat) -> Void
    var loaded: (json: String, dark: Bool)?

    init(onHeight: @escaping (CGFloat) -> Void) {
        self.onHeight = onHeight
    }

    func userContentController(_ controller: WKUserContentController, didReceive message: WKScriptMessage) {
        guard let size = message.body as? [String: Any],
              let height = (size["height"] as? NSNumber)?.doubleValue else { return }
        DispatchQueue.main.async { self.onHeight(CGFloat(height)) }
    }

    func makeWebView() -> WKWebView {
        let configuration = WKWebViewConfiguration()
        configuration.userContentController.add(self, name: "atlasSize")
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

    func update(_ web: WKWebView, json: String, dark: Bool) {
        guard loaded?.json != json || loaded?.dark != dark else { return }
        loaded = (json, dark)
        let controller = web.configuration.userContentController
        controller.removeAllUserScripts()
        controller.addUserScript(WKUserScript(source: DSAtlasWebView.Engine.bootstrap(json: json, dark: dark),
                                              injectionTime: .atDocumentStart, forMainFrameOnly: true))
        web.loadFileURL(DSAtlasWebView.Engine.page, allowingReadAccessTo: DSAtlasWebView.Engine.directory)
    }

    static func dismantle(_ web: WKWebView) {
        web.configuration.userContentController.removeScriptMessageHandler(forName: "atlasSize")
    }
}

#if os(macOS)
struct AtlasWebHost: NSViewRepresentable {
    let json: String
    let dark: Bool
    let onHeight: (CGFloat) -> Void

    func makeCoordinator() -> AtlasWebCoordinator { AtlasWebCoordinator(onHeight: onHeight) }

    func makeNSView(context: Context) -> WKWebView { context.coordinator.makeWebView() }

    func updateNSView(_ web: WKWebView, context: Context) {
        context.coordinator.onHeight = onHeight
        context.coordinator.update(web, json: json, dark: dark)
    }

    static func dismantleNSView(_ web: WKWebView, coordinator: AtlasWebCoordinator) {
        AtlasWebCoordinator.dismantle(web)
    }
}
#else
struct AtlasWebHost: UIViewRepresentable {
    let json: String
    let dark: Bool
    let onHeight: (CGFloat) -> Void

    func makeCoordinator() -> AtlasWebCoordinator { AtlasWebCoordinator(onHeight: onHeight) }

    func makeUIView(context: Context) -> WKWebView { context.coordinator.makeWebView() }

    func updateUIView(_ web: WKWebView, context: Context) {
        context.coordinator.onHeight = onHeight
        context.coordinator.update(web, json: json, dark: dark)
    }

    static func dismantleUIView(_ web: WKWebView, coordinator: AtlasWebCoordinator) {
        AtlasWebCoordinator.dismantle(web)
    }
}
#endif
