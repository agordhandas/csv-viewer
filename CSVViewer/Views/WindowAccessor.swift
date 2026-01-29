import SwiftUI
import AppKit

/// Provides access to the underlying NSWindow
struct WindowAccessor: NSViewRepresentable {
    @Binding var window: NSWindow?

    func makeNSView(context: Context) -> NSView {
        let view = NSView()
        DispatchQueue.main.async {
            self.window = view.window
        }
        return view
    }

    func updateNSView(_ nsView: NSView, context: Context) {
        DispatchQueue.main.async {
            if self.window != nsView.window {
                self.window = nsView.window
            }
        }
    }
}

/// View modifier to access the window
extension View {
    func windowAccessor(_ window: Binding<NSWindow?>) -> some View {
        background(WindowAccessor(window: window))
    }
}
