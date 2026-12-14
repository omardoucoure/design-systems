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
        var candidate: UIView? = superview
        while let view = candidate {
            if let textView = view.firstTextView { return textView }
            candidate = view.superview
        }
        return nil
    }

    var firstTextView: UITextView? {
        if let textView = self as? UITextView { return textView }
        return subviews.lazy.compactMap(\.firstTextView).first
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
        var candidate: NSView? = superview
        while let view = candidate {
            if let textView = view.firstTextView { return textView }
            candidate = view.superview
        }
        return nil
    }

    var firstTextView: NSTextView? {
        if let textView = self as? NSTextView { return textView }
        if let scrollView = self as? NSScrollView, let textView = scrollView.documentView as? NSTextView {
            return textView
        }
        return subviews.lazy.compactMap(\.firstTextView).first
    }
}
#endif
