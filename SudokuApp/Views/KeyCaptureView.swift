import AppKit
import SwiftUI

struct KeyCaptureView: NSViewRepresentable {
    var onKeyDown: (String, UInt16, NSEvent.ModifierFlags) -> Void

    func makeNSView(context: Context) -> CaptureNSView {
        let view = CaptureNSView()
        view.onKeyDown = onKeyDown
        DispatchQueue.main.async {
            view.window?.makeFirstResponder(view)
        }
        return view
    }

    func updateNSView(_ nsView: CaptureNSView, context: Context) {
        nsView.onKeyDown = onKeyDown
        DispatchQueue.main.async {
            nsView.window?.makeFirstResponder(nsView)
        }
    }
}

final class CaptureNSView: NSView {
    var onKeyDown: ((String, UInt16, NSEvent.ModifierFlags) -> Void)?

    override var acceptsFirstResponder: Bool { true }

    override func keyDown(with event: NSEvent) {
        onKeyDown?(event.charactersIgnoringModifiers ?? "", event.keyCode, event.modifierFlags)
    }
}
