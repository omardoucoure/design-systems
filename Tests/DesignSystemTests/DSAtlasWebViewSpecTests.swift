import XCTest
@testable import DesignSystem

final class DSAtlasWebViewSpecTests: XCTestCase {
    private var engine: URL { DSAtlasWebView.Engine.directory }

    func testTheEngineShipsInsideThePackage() throws {
        XCTAssertTrue(FileManager.default.fileExists(atPath: DSAtlasWebView.Engine.page.path))
        for file in DSAtlasWebView.Engine.files {
            XCTAssertTrue(FileManager.default.fileExists(atPath: engine.appendingPathComponent(file).path), file)
        }
    }

    func testTheEngineMatchesTheAtlasSkill() throws {
        let skill = FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent(".claude/skills/atlas-diagram/assets")
        guard FileManager.default.fileExists(atPath: skill.path) else { throw XCTSkip("atlas skill not installed") }
        for file in DSAtlasWebView.Engine.skillFiles {
            let ours = try Data(contentsOf: engine.appendingPathComponent(file))
            let theirs = try Data(contentsOf: skill.appendingPathComponent(file))
            XCTAssertEqual(ours, theirs, "\(file) differs from the atlas skill; copy it again")
        }
    }

    func testThePageWorksOfflineAndWithoutTheLiveMode() throws {
        let html = try String(contentsOf: DSAtlasWebView.Engine.page, encoding: .utf8)
        XCTAssertFalse(html.contains("googleapis"))
        XCTAssertFalse(html.contains("data.js"))
        XCTAssertFalse(html.contains("atlas-live.js"))
        XCTAssertTrue(html.contains("atlas.js"))
    }

    func testTheBoardIsNeverZoomedLikeThePFUStudioWindow() throws {
        let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
        let host = try String(contentsOf: root.appendingPathComponent("Sources/DesignSystem/Components/DSAtlasWebHost.swift"), encoding: .utf8)
        XCTAssertFalse(host.contains("pageZoom"))
    }

    func testTheHeightIsTheReportedBoardHeight() {
        XCTAssertEqual(DSAtlasWebView.Metrics.height(reported: 640), 640)
        XCTAssertEqual(DSAtlasWebView.Metrics.height(reported: -3), 0)
    }

    func testTheBootstrapHandsTheDataAndTheColourModeToThePage() {
        let dark = DSAtlasWebView.Engine.bootstrap(json: #"{"rows":[]}"#, dark: true)
        XCTAssertTrue(dark.contains(#"window.ATLAS = {"rows":[]};"#))
        XCTAssertTrue(dark.contains("darkRounded"))
        XCTAssertTrue(dark.contains("window.ATLAS_EMBED = true;"))
        XCTAssertTrue(DSAtlasWebView.Engine.bootstrap(json: "{}", dark: false).contains("lightRounded"))
    }

    func testTheEmbeddedAtlasSitsOnASurfaceTokenNotTheWhiteOverlay() {
        let page = DSAtlasWebView.Engine.bootstrap(json: "{}", dark: false)
        XCTAssertTrue(page.contains(#"setProperty("--at-bg", "var(--surface-inset)")"#))
    }

    func testTheEmbeddedAtlasHasTheCardCornerRadius() {
        let theme = ThemeConfiguration(brand: .coralCamo, style: .lightRounded)
        XCTAssertEqual(DSAtlasWebView.Metrics.radius(theme: theme), theme.radius.xl)
    }

    func testCardsSideBySideKeepTheGapBetweenPanels() throws {
        let html = try String(contentsOf: DSAtlasWebView.Engine.page, encoding: .utf8)
        XCTAssertTrue(html.contains(#".at-panel[data-dir="row"] .at-cards { column-gap: var(--at-row-space); }"#))
    }

    func testTheCardDetailFitsInsideTheEmbeddedBoard() throws {
        let html = try String(contentsOf: DSAtlasWebView.Engine.page, encoding: .utf8)
        XCTAssertTrue(html.contains("html.is-embed .at-detail { left: var(--space-sm); right: var(--space-sm); bottom: var(--space-sm); width: auto; }"))
    }

    func testTheNativeBoardIsGone() {
        let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
        let path = root.appendingPathComponent("Sources/DesignSystem/Components/DSAtlasBoard.swift").path
        XCTAssertFalse(FileManager.default.fileExists(atPath: path))
    }

    func testTheAtlasWaitsForPlayThenOffersReplay() {
        XCTAssertFalse(DSAtlasWebView.Playback.ready.showsReplay)
        XCTAssertTrue(DSAtlasWebView.Playback.playing.showsReplay)
        XCTAssertTrue(DSAtlasWebView.Playback.ended.showsReplay)
        XCTAssertEqual(DSAtlasWebView.Engine.playScript, "window.atlas && window.atlas.play(0);")
    }

    func testTheHostForwardsTheEndOfThePlay() throws {
        let host = try String(contentsOf: DSAtlasWebView.Engine.directory.appendingPathComponent("host.js"), encoding: .utf8)
        XCTAssertTrue(host.contains("atlas:ended"))
        XCTAssertTrue(host.contains("atlasState"))
    }

    func testThePlayButtonSitsATokenGapUnderTheBoard() {
        XCTAssertEqual(DSAtlasWebView.Metrics.buttonGap, SpacingTokens.shared.md)
    }
}
