import SwiftUI

#if canImport(UIKit)
import UIKit
#elseif canImport(AppKit)
import AppKit
#endif

extension View {
    func flattenedTextContainerInset(kern: CGFloat, text: String) -> some View {
        modifier(FlattenedTextContainerInset(kern: kern, text: text))
    }
}

private struct FlattenedTextContainerInset: ViewModifier {
    let kern: CGFloat
    let text: String

    func body(content: Content) -> some View {
        content.background(TextContainerInsetFlattener(kern: kern, text: text))
    }
}

#if canImport(UIKit)
private struct TextContainerInsetFlattener: UIViewRepresentable {
    let kern: CGFloat
    let text: String

    func makeUIView(context: Context) -> UIView {
        let probe = UIView(frame: .zero)
        probe.isUserInteractionEnabled = false
        return probe
    }

    func updateUIView(_ probe: UIView, context: Context) {
        DispatchQueue.main.async {
            guard let textView = probe.enclosingTextView else { return }
            let inset = DSTextArea.Geometry.editorTextContainerInset
            textView.textContainerInset = UIEdgeInsets(top: inset.height, left: inset.width,
                                                       bottom: inset.height, right: inset.width)
            textView.textContainer.lineFragmentPadding = DSTextArea.Geometry.editorLineFragmentPadding
            textView.typingAttributes[.kern] = kern
            textView.textStorage.addAttribute(.kern, value: kern,
                                              range: NSRange(location: 0, length: textView.textStorage.length))
        }
    }
}

private extension UIView {
    var enclosingTextView: UITextView? {
        guard let window else { return nil }
        let center = convert(CGPoint(x: bounds.midX, y: bounds.midY), to: window)
        return window.textViews.min { a, b in
            a.distance(from: center, in: window) < b.distance(from: center, in: window)
        }
    }

    var textViews: [UITextView] {
        (self as? UITextView).map { [$0] } ?? subviews.flatMap(\.textViews)
    }

    func distance(from point: CGPoint, in window: UIWindow) -> CGFloat {
        let center = convert(CGPoint(x: bounds.midX, y: bounds.midY), to: window)
        return hypot(center.x - point.x, center.y - point.y)
    }
}
#elseif canImport(AppKit)
private struct TextContainerInsetFlattener: NSViewRepresentable {
    let kern: CGFloat
    let text: String

    func makeNSView(context: Context) -> NSView {
        NSView(frame: .zero)
    }

    func updateNSView(_ probe: NSView, context: Context) {
        DispatchQueue.main.async {
            guard let textView = probe.enclosingTextView else { return }
            textView.textContainerInset = DSTextArea.Geometry.editorTextContainerInset
            textView.textContainer?.lineFragmentPadding = DSTextArea.Geometry.editorLineFragmentPadding
            textView.typingAttributes[.kern] = kern
            textView.textStorage?.addAttribute(.kern, value: kern,
                                               range: NSRange(location: 0, length: textView.textStorage?.length ?? 0))
        }
    }
}

private extension NSView {
    var enclosingTextView: NSTextView? {
        guard let root = window?.contentView else { return nil }
        let center = convert(CGPoint(x: bounds.midX, y: bounds.midY), to: nil)
        return root.textViews.min { a, b in
            a.distance(from: center) < b.distance(from: center)
        }
    }

    var textViews: [NSTextView] {
        if let textView = self as? NSTextView { return [textView] }
        return subviews.flatMap(\.textViews)
    }

    func distance(from point: CGPoint) -> CGFloat {
        let frame = (enclosingScrollView ?? self).convert((enclosingScrollView ?? self).bounds, to: nil)
        return hypot(frame.midX - point.x, frame.midY - point.y)
    }
}
#endif
