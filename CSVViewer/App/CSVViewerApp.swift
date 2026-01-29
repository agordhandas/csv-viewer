import SwiftUI

@main
struct CSVViewerApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    @ObservedObject private var recentFiles = RecentFilesStore.shared

    var body: some Scene {
        Settings {
            EmptyView()
        }
        .commands {
            // File menu
            CommandGroup(replacing: .newItem) {
                Button("Open...") {
                    NSApp.sendAction(#selector(AppDelegate.openDocument(_:)), to: nil, from: nil)
                }
                .keyboardShortcut("o", modifiers: .command)

                Menu("Open Recent") {
                    if recentFiles.recentFiles.isEmpty {
                        Text("No Recent Files")
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(recentFiles.recentFiles, id: \.self) { url in
                            Button(url.lastPathComponent) {
                                Task { @MainActor in
                                    appDelegate.openFile(url: url)
                                }
                            }
                        }

                        Divider()

                        Button("Clear Recent Files") {
                            recentFiles.clearRecentFiles()
                        }
                    }
                }

                Divider()

                Button("New Tab") {
                    NSApp.sendAction(#selector(AppDelegate.newTab(_:)), to: nil, from: nil)
                }
                .keyboardShortcut("t", modifiers: .command)

                Button("Close Tab") {
                    NSApp.sendAction(#selector(AppDelegate.closeTab(_:)), to: nil, from: nil)
                }
                .keyboardShortcut("w", modifiers: .command)
            }

            // View menu
            CommandGroup(after: .toolbar) {
                Divider()

                Button("Zoom In") {
                    NSApp.sendAction(#selector(AppDelegate.zoomIn(_:)), to: nil, from: nil)
                }
                .keyboardShortcut("+", modifiers: .command)

                Button("Zoom Out") {
                    NSApp.sendAction(#selector(AppDelegate.zoomOut(_:)), to: nil, from: nil)
                }
                .keyboardShortcut("-", modifiers: .command)

                Button("Actual Size") {
                    NSApp.sendAction(#selector(AppDelegate.actualSize(_:)), to: nil, from: nil)
                }
                .keyboardShortcut("0", modifiers: .command)

                Divider()

                Button("Reload") {
                    NSApp.sendAction(#selector(AppDelegate.reloadDocument(_:)), to: nil, from: nil)
                }
                .keyboardShortcut("r", modifiers: .command)
            }

            // Tab navigation
            CommandGroup(after: .windowArrangement) {
                Divider()

                Button("Select Previous Tab") {
                    NSApp.sendAction(#selector(AppDelegate.selectPreviousTab(_:)), to: nil, from: nil)
                }
                .keyboardShortcut("[", modifiers: [.command, .shift])

                Button("Select Next Tab") {
                    NSApp.sendAction(#selector(AppDelegate.selectNextTab(_:)), to: nil, from: nil)
                }
                .keyboardShortcut("]", modifiers: [.command, .shift])

                Divider()

                // Tab selection shortcuts (Cmd+1 through Cmd+9)
                ForEach(1...9, id: \.self) { index in
                    Button("Select Tab \(index)") {
                        selectTab(index: index)
                    }
                    .keyboardShortcut(KeyEquivalent(Character("\(index)")), modifiers: .command)
                }
            }
        }
    }

    private func selectTab(index: Int) {
        let selector = Selector("selectTab\(index):")
        NSApp.sendAction(selector, to: nil, from: nil)
    }
}
