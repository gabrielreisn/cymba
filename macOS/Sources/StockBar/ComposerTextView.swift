import AppKit
import SwiftUI

/// The AI composer's text area: Return sends, Shift-Return (or Option-Return) starts a new line. An AppKit text
/// view because SwiftUI's TextEditor gives no reliable way to tell the two apart. Reports the height of its text
/// so the composer can grow with it.
struct ComposerTextView: NSViewRepresentable {
    @Binding var text: String
    /// The laid-out height of the text, one line at least.
    @Binding var contentHeight: CGFloat
    /// Scrolls instead of growing past this.
    var maxHeight: CGFloat
    /// Changing it puts the cursor in the text view.
    var focusRequest: Int
    var onSubmit: () -> Void

    static var font: NSFont { .preferredFont(forTextStyle: .body) }
    static var lineHeight: CGFloat { NSLayoutManager().defaultLineHeight(for: font) }

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    func makeNSView(context: Context) -> NSScrollView {
        let scrollView = NSScrollView()
        scrollView.drawsBackground = false
        scrollView.borderType = .noBorder
        scrollView.hasVerticalScroller = false
        scrollView.autohidesScrollers = true

        let textView = SubmittingTextView()
        textView.delegate = context.coordinator
        textView.isRichText = false
        textView.importsGraphics = false
        textView.allowsUndo = true
        textView.drawsBackground = false
        textView.font = Self.font
        textView.textColor = .labelColor
        textView.textContainerInset = .zero
        textView.minSize = .zero
        textView.maxSize = NSSize(width: CGFloat.greatestFiniteMagnitude, height: CGFloat.greatestFiniteMagnitude)
        textView.isVerticallyResizable = true
        textView.isHorizontallyResizable = false
        textView.autoresizingMask = [.width]
        textView.textContainer?.widthTracksTextView = true
        textView.textContainer?.containerSize = NSSize(width: 0, height: CGFloat.greatestFiniteMagnitude)
        textView.onSubmit = { [weak coordinator = context.coordinator] in coordinator?.parent.onSubmit() }
        textView.onWidthChange = { [weak coordinator = context.coordinator, weak textView] in
            if let textView { coordinator?.measure(textView) }
        }
        scrollView.documentView = textView
        return scrollView
    }

    func updateNSView(_ scrollView: NSScrollView, context: Context) {
        context.coordinator.parent = self
        guard let textView = scrollView.documentView as? SubmittingTextView else { return }
        if textView.string != text {
            textView.string = text
            context.coordinator.measure(textView)
        }
        if context.coordinator.focusRequest != focusRequest {
            context.coordinator.focusRequest = focusRequest
            DispatchQueue.main.async { textView.window?.makeFirstResponder(textView) }
        }
    }

    final class Coordinator: NSObject, NSTextViewDelegate {
        var parent: ComposerTextView
        var focusRequest: Int

        init(_ parent: ComposerTextView) {
            self.parent = parent
            focusRequest = parent.focusRequest - 1  // Focus on first appearance.
        }

        func textDidChange(_ notification: Notification) {
            guard let textView = notification.object as? NSTextView else { return }
            parent.text = textView.string
            measure(textView)
        }

        /// Reports the text's height and shows the scroller only once it no longer fits.
        func measure(_ textView: NSTextView) {
            guard let layout = textView.layoutManager, let container = textView.textContainer else { return }
            layout.ensureLayout(for: container)
            var height = layout.usedRect(for: container).height
            // An empty last line after a trailing newline isn't in usedRect; count it so the cursor stays visible.
            if textView.string.hasSuffix("\n") { height += ComposerTextView.lineHeight }
            height = max(ceil(height), ComposerTextView.lineHeight)
            textView.enclosingScrollView?.hasVerticalScroller = height > parent.maxHeight
            // Not during SwiftUI's view update.
            DispatchQueue.main.async { [parent] in
                if parent.contentHeight != height { parent.contentHeight = height }
            }
        }
    }
}

/// Sends on Return; any modifier (Shift, Option) keeps the text view's own newline. Text still being composed
/// with an input method (accents, CJK) gets Return as usual, to confirm it.
final class SubmittingTextView: NSTextView {
    var onSubmit: (() -> Void)?
    var onWidthChange: (() -> Void)?

    override func keyDown(with event: NSEvent) {
        let isReturn = event.keyCode == 36 || event.keyCode == 76  // Return, keypad Enter.
        let modifiers = event.modifierFlags.intersection([.shift, .option, .control, .command])
        if isReturn, modifiers.isEmpty, !hasMarkedText() {
            onSubmit?()
            return
        }
        super.keyDown(with: event)
    }

    override func setFrameSize(_ newSize: NSSize) {
        let widthChanged = newSize.width != frame.width
        super.setFrameSize(newSize)
        if widthChanged { onWidthChange?() }
    }
}
