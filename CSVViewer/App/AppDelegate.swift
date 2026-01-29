import AppKit
import SwiftUI

/// App delegate handling window management, file opening, and tab lifecycle
@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {

    private var documentStates: [UUID: DocumentState] = [:]
    private var windowControllers: [NSWindowController] = []

    func applicationDidFinishLaunching(_ notification: Notification) {
        // Ensure app appears in Dock and can be activated
        NSApp.setActivationPolicy(.regular)

        // Set the app icon after activation policy is set
        AppIcon.setAppIcon()

        // Activate the app (important when running from command line)
        NSApp.activate(ignoringOtherApps: true)

        // Restore previously open files
        restoreSession()
    }

    func applicationWillTerminate(_ notification: Notification) {
        // Save current session
        saveSession()
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        false
    }

    func applicationSupportsSecureRestorableState(_ app: NSApplication) -> Bool {
        true
    }

    // MARK: - File Opening

    func application(_ application: NSApplication, open urls: [URL]) {
        for url in urls where url.isCSVFile {
            openFile(url: url)
        }
    }

    @objc func openDocument(_ sender: Any?) {
        let panel = NSOpenPanel()
        panel.allowsMultipleSelection = true
        panel.canChooseDirectories = false
        panel.canChooseFiles = true
        panel.allowedContentTypes = [.commaSeparatedText]

        panel.begin { response in
            guard response == .OK else { return }

            Task { @MainActor in
                for url in panel.urls {
                    self.openFile(url: url)
                }
            }
        }
    }

    func openFile(url: URL) {
        // Check if already open
        if let existingWindow = findWindow(for: url) {
            existingWindow.makeKeyAndOrderFront(nil)
            return
        }

        // Check if the current key window is empty and can be reused
        if let keyWindow = NSApp.keyWindow,
           let keyWindowID = keyWindow.identifier?.rawValue,
           let windowUUID = UUID(uuidString: keyWindowID),
           let emptyState = documentStates[windowUUID],
           emptyState.fileURL == nil && !emptyState.hasContent {
            // Reuse the current empty window/tab
            emptyState.fileURL = url
            emptyState.loadDocument()
            keyWindow.title = url.displayName
            RecentFilesStore.shared.addRecentFile(url)
            OpenFilesStore.shared.addOpenFile(url)
            return
        }

        // Check if there's any other empty window we can reuse
        if let (emptyWindowID, emptyState) = documentStates.first(where: { $0.value.fileURL == nil && !$0.value.hasContent }),
           let emptyWindow = windowControllers.first(where: { $0.window?.identifier?.rawValue == emptyWindowID.uuidString })?.window {
            // Reuse the empty window
            emptyState.fileURL = url
            emptyState.loadDocument()
            emptyWindow.title = url.displayName
            emptyWindow.makeKeyAndOrderFront(nil)
            RecentFilesStore.shared.addRecentFile(url)
            OpenFilesStore.shared.addOpenFile(url)
            return
        }

        let documentState = DocumentState(url: url)
        let windowID = UUID()
        documentStates[windowID] = documentState

        let contentView = ContentView(documentState: documentState)
        let hostingController = NSHostingController(rootView: contentView)

        let window = NSWindow(contentViewController: hostingController)
        window.title = url.displayName
        window.setContentSize(NSSize(width: 900, height: 600))
        window.minSize = NSSize(width: 400, height: 300)
        window.styleMask = [.titled, .closable, .miniaturizable, .resizable]
        window.tabbingMode = .automatic
        window.identifier = NSUserInterfaceItemIdentifier(windowID.uuidString)

        let windowController = NSWindowController(window: window)
        windowControllers.append(windowController)

        // Add as a tab to existing window if one exists
        if let keyWindow = NSApp.keyWindow, keyWindow.tabbingMode != .disallowed {
            keyWindow.addTabbedWindow(window, ordered: .above)
        }
        window.makeKeyAndOrderFront(nil)

        // Add to recent files
        RecentFilesStore.shared.addRecentFile(url)
        OpenFilesStore.shared.addOpenFile(url)

        // Handle window close
        let closingWindowID = windowID
        NotificationCenter.default.addObserver(
            forName: NSWindow.willCloseNotification,
            object: window,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor in
                guard let self = self else { return }

                if let url = self.documentStates[closingWindowID]?.fileURL {
                    OpenFilesStore.shared.removeOpenFile(url)
                }

                self.documentStates.removeValue(forKey: closingWindowID)
                self.windowControllers.removeAll { $0.window?.identifier?.rawValue == closingWindowID.uuidString }
            }
        }
    }

    private func findWindow(for url: URL) -> NSWindow? {
        for (id, state) in documentStates {
            if state.fileURL == url {
                return windowControllers.first {
                    $0.window?.identifier?.rawValue == id.uuidString
                }?.window
            }
        }
        return nil
    }

    private func getURL(for id: UUID) -> URL? {
        documentStates[id]?.fileURL
    }

    // MARK: - Session Management

    private func saveSession() {
        let urls = documentStates.values.compactMap { $0.fileURL }
        OpenFilesStore.shared.setOpenFiles(urls)
    }

    private func restoreSession() {
        let urls = OpenFilesStore.shared.openFiles
        if urls.isEmpty {
            // Open empty window if no session to restore
            openEmptyWindow()
        } else {
            for url in urls {
                openFile(url: url)
            }
        }
    }

    func openEmptyWindow() {
        let documentState = DocumentState()
        let windowID = UUID()
        documentStates[windowID] = documentState

        let contentView = ContentView(documentState: documentState)
        let hostingController = NSHostingController(rootView: contentView)

        let window = NSWindow(contentViewController: hostingController)
        window.title = "CSV Viewer"
        window.setContentSize(NSSize(width: 900, height: 600))
        window.minSize = NSSize(width: 400, height: 300)
        window.styleMask = [.titled, .closable, .miniaturizable, .resizable]
        window.tabbingMode = .automatic
        window.identifier = NSUserInterfaceItemIdentifier(windowID.uuidString)

        let windowController = NSWindowController(window: window)
        windowController.showWindow(nil)
        windowControllers.append(windowController)

        // Ensure window comes to front
        window.makeKeyAndOrderFront(nil)
    }

    // MARK: - Tab Management

    @objc func newTab(_ sender: Any?) {
        guard let keyWindow = NSApp.keyWindow else {
            openEmptyWindow()
            return
        }

        let documentState = DocumentState()
        let windowID = UUID()
        documentStates[windowID] = documentState

        let contentView = ContentView(documentState: documentState)
        let hostingController = NSHostingController(rootView: contentView)

        let newWindow = NSWindow(contentViewController: hostingController)
        newWindow.title = "Untitled"
        newWindow.setContentSize(NSSize(width: 900, height: 600))
        newWindow.minSize = NSSize(width: 400, height: 300)
        newWindow.styleMask = [.titled, .closable, .miniaturizable, .resizable]
        newWindow.tabbingMode = .automatic
        newWindow.identifier = NSUserInterfaceItemIdentifier(windowID.uuidString)

        keyWindow.addTabbedWindow(newWindow, ordered: .above)
        newWindow.makeKeyAndOrderFront(nil)
    }

    @objc func closeTab(_ sender: Any?) {
        NSApp.keyWindow?.close()
    }

    // MARK: - Zoom

    @objc func zoomIn(_ sender: Any?) {
        currentDocumentState?.zoomIn()
    }

    @objc func zoomOut(_ sender: Any?) {
        currentDocumentState?.zoomOut()
    }

    @objc func actualSize(_ sender: Any?) {
        currentDocumentState?.resetZoom()
    }

    @objc func reloadDocument(_ sender: Any?) {
        currentDocumentState?.reload()
    }

    private var currentDocumentState: DocumentState? {
        guard let window = NSApp.keyWindow,
              let identifier = window.identifier?.rawValue,
              let id = UUID(uuidString: identifier) else {
            return nil
        }
        return documentStates[id]
    }

    // MARK: - Tab Selection (Cmd+1-9)

    @objc func selectTab1(_ sender: Any?) { selectTab(at: 0) }
    @objc func selectTab2(_ sender: Any?) { selectTab(at: 1) }
    @objc func selectTab3(_ sender: Any?) { selectTab(at: 2) }
    @objc func selectTab4(_ sender: Any?) { selectTab(at: 3) }
    @objc func selectTab5(_ sender: Any?) { selectTab(at: 4) }
    @objc func selectTab6(_ sender: Any?) { selectTab(at: 5) }
    @objc func selectTab7(_ sender: Any?) { selectTab(at: 6) }
    @objc func selectTab8(_ sender: Any?) { selectTab(at: 7) }
    @objc func selectTab9(_ sender: Any?) { selectTab(at: 8) }

    private func selectTab(at index: Int) {
        guard let keyWindow = NSApp.keyWindow else { return }
        let tabbedWindows = keyWindow.tabbedWindows ?? [keyWindow]

        if index < tabbedWindows.count {
            tabbedWindows[index].makeKeyAndOrderFront(nil)
        }
    }

    @objc func selectPreviousTab(_ sender: Any?) {
        guard let keyWindow = NSApp.keyWindow else { return }
        let tabbedWindows = keyWindow.tabbedWindows ?? [keyWindow]

        if let currentIndex = tabbedWindows.firstIndex(of: keyWindow) {
            let previousIndex = currentIndex == 0 ? tabbedWindows.count - 1 : currentIndex - 1
            tabbedWindows[previousIndex].makeKeyAndOrderFront(nil)
        }
    }

    @objc func selectNextTab(_ sender: Any?) {
        guard let keyWindow = NSApp.keyWindow else { return }
        let tabbedWindows = keyWindow.tabbedWindows ?? [keyWindow]

        if let currentIndex = tabbedWindows.firstIndex(of: keyWindow) {
            let nextIndex = (currentIndex + 1) % tabbedWindows.count
            tabbedWindows[nextIndex].makeKeyAndOrderFront(nil)
        }
    }
}
