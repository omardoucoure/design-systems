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

    func testTheBoardShrinksToFitButNeverGrows() {
        XCTAssertEqual(DSAtlasWebView.Metrics.zoom(boardWidth: 900, available: 600), 600.0 / 900.0, accuracy: 0.0001)
        XCTAssertEqual(DSAtlasWebView.Metrics.zoom(boardWidth: 600, available: 900), 1)
        XCTAssertEqual(DSAtlasWebView.Metrics.zoom(boardWidth: 0, available: 900), 1)
    }

    func testTheHeightFollowsTheZoomedBoard() {
        XCTAssertEqual(DSAtlasWebView.Metrics.height(boardHeight: 600, zoom: 0.5), 300)
    }

    func testTheBootstrapHandsTheDataAndTheColourModeToThePage() {
        let dark = DSAtlasWebView.Engine.bootstrap(json: #"{"rows":[]}"#, dark: true)
        XCTAssertTrue(dark.contains(#"window.ATLAS = {"rows":[]};"#))
        XCTAssertTrue(dark.contains("darkRounded"))
        XCTAssertTrue(DSAtlasWebView.Engine.bootstrap(json: "{}", dark: false).contains("lightRounded"))
    }

    func testTheNativeBoardIsGone() {
        let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
        let path = root.appendingPathComponent("Sources/DesignSystem/Components/DSAtlasBoard.swift").path
        XCTAssertFalse(FileManager.default.fileExists(atPath: path))
    }
}
