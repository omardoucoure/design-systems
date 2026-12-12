import XCTest
import SwiftUI
@testable import DesignSystem

final class FigmaTokenParitySpecTests: XCTestCase {
    private static let root = URL(fileURLWithPath: #filePath)
        .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()

    private func json(_ path: String) throws -> [String: Any] {
        let data = try Data(contentsOf: Self.root.appendingPathComponent(path))
        return try XCTUnwrap(JSONSerialization.jsonObject(with: data) as? [String: Any])
    }

    private func figmaColorVariables() throws -> [(group: String, name: String, light: String, dark: String)] {
        let tokens = try json("tokens/tokens.json")
        var result: [(String, String, String, String)] = []
        for group in ["surface", "text", "border"] {
            let variables = try XCTUnwrap(tokens[group] as? [String: Any])
            for (name, value) in variables {
                guard let modes = value as? [String: Any],
                      let light = modes["lightRounded"] as? String,
                      let dark = modes["darkRounded"] as? String else { continue }
                result.append((group, name, light, dark))
            }
        }
        return result.sorted { $0.1 < $1.1 }
    }

    private func swiftName(_ figmaName: String) -> String {
        figmaName.replacingOccurrences(of: "_", with: "")
    }

    private func property(_ name: String, of value: Any) -> Any? {
        Mirror(reflecting: value).children.first { $0.label == name }?.value
    }

    private func primitive(_ reference: String, in primitives: BrandPrimitives) -> Color? {
        let parts = reference.split(separator: ".", maxSplits: 1).map(String.init)
        guard parts.count == 2 else { return nil }
        if parts[0] == "neutrals" {
            let step = "n" + parts[1].replacingOccurrences(of: ".", with: "")
            return property(step, of: primitives.neutrals) as? Color
        }
        return property(parts[1], of: primitives) as? Color
    }

    func testEverySwiftColorTokenMatchesTheFigmaVariableInEveryBrandAndMode() throws {
        let variables = try figmaColorVariables()
        XCTAssertGreaterThan(variables.count, 15)
        for brand in Brand.allCases {
            let primitives = brand.primitives
            for (style, isDark) in [(Style.lightRounded, false), (Style.darkRounded, true), (Style.lightSharp, false), (Style.darkSharp, true)] {
                let tokens = style.resolveColors(from: primitives)
                for variable in variables {
                    let reference = isDark ? variable.dark : variable.light
                    let swift = try XCTUnwrap(property(swiftName(variable.name), of: tokens) as? Color, "Swift has no \(swiftName(variable.name))")
                    let figma = try XCTUnwrap(primitive(reference, in: primitives), "unknown primitive \(reference)")
                    XCTAssertEqual(swift, figma, "\(brand.rawValue) \(isDark ? "dark" : "light"): \(variable.name) must be \(reference)")
                }
            }
        }
    }

    func testEverySwiftPrimitiveMatchesTheFigmaHex() throws {
        let colors = try XCTUnwrap(try json("tokens/primitives.json")["colors"] as? [String: Any])
        for (group, values) in colors {
            guard let steps = values as? [String: Any] else { continue }
            for (step, perBrand) in steps {
                guard let hexes = perBrand as? [String: String] else { continue }
                for brand in Brand.allCases {
                    guard let hex = hexes[brand.rawValue] else { continue }
                    let reference = group == "brand" ? "brand.\(step)" : "neutrals.\(step)"
                    guard let swift = primitive(reference, in: brand.primitives) else { continue }
                    XCTAssertEqual(swift, Color(hex: hex), "\(brand.rawValue) \(reference) must be \(hex)")
                }
            }
        }
    }

    private static let webRoles: [(web: String, figma: String)] = [
        ("--surface-page", "surfaceNeutral0_5"),
        ("--surface-card", "surfaceNeutral2"),
        ("--surface-card-strong", "surfacePrimary100"),
        ("--surface-card-accent", "surfaceSecondary100"),
        ("--text-primary", "textNeutral9"),
        ("--text-secondary", "textNeutral8"),
        ("--text-on-primary", "textNeutral0_5"),
        ("--text-on-accent", "textNeutral9"),
    ]

    private func webBlock(_ css: String, selector: String) throws -> [String: String] {
        let start = try XCTUnwrap(css.range(of: selector + " {"), "missing \(selector)")
        let end = try XCTUnwrap(css.range(of: "}", range: start.upperBound..<css.endIndex))
        var result: [String: String] = [:]
        for line in css[start.upperBound..<end.lowerBound].split(separator: "\n") {
            let parts = line.split(separator: ":", maxSplits: 1).map { $0.trimmingCharacters(in: .whitespaces) }
            guard parts.count == 2 else { continue }
            result[parts[0]] = parts[1].trimmingCharacters(in: CharacterSet(charactersIn: ";"))
        }
        return result
    }

    private func figmaReference(ofWeb value: String) -> String? {
        guard value.hasPrefix("var(--"), value.hasSuffix(")") else { return nil }
        let name = String(value.dropFirst(6).dropLast())
        if name.hasPrefix("n-") { return "neutrals." + name.dropFirst(2).replacingOccurrences(of: "_", with: ".") }
        if name.hasPrefix("p-") { return "brand.primary" + name.dropFirst(2) }
        if name.hasPrefix("s-") { return "brand.secondary" + name.dropFirst(2) }
        return nil
    }

    func testWebSemanticTokensMatchTheFigmaVariables() throws {
        let css = try String(contentsOf: Self.root.appendingPathComponent("Sources/DesignSystem/Atlas/tokens.css"), encoding: .utf8)
        let variables = Dictionary(uniqueKeysWithValues: try figmaColorVariables().map { ($0.name, ($0.light, $0.dark)) })
        for (selector, isDark) in [("[data-style^=\"light\"]", false), ("[data-style^=\"dark\"]", true)] {
            let block = try webBlock(css, selector: selector)
            for role in Self.webRoles {
                let expected = try XCTUnwrap(variables[role.figma])
                let value = try XCTUnwrap(block[role.web], "web is missing \(role.web)")
                XCTAssertEqual(figmaReference(ofWeb: value), isDark ? expected.1 : expected.0,
                               "web \(isDark ? "dark" : "light") \(role.web) is \(value), Figma \(role.figma)")
            }
        }
    }
}
