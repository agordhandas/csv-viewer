# CSV Viewer

A native macOS CSV viewer built with SwiftUI and WebKit.

## Features

- **Fast Rendering**: WebKit-based table rendering with smooth scrolling
- **Tab Support**: Open multiple CSV files in tabs (Cmd+T for new tab)
- **Auto-Detect Delimiter**: Supports comma, semicolon, tab, and pipe delimiters
- **Dark Mode**: Full support for macOS light and dark appearance
- **Zoom**: Cmd+/- to zoom in/out
- **Session Restore**: Automatically reopens files from previous session
- **RFC 4180 Compliant**: Proper handling of quoted fields, escaped quotes, and newlines

## Requirements

- macOS 14.0 (Sonoma) or later
- Xcode 15.0 or later (for building)
- Swift 6.0

## Running

```bash
# Run from source (development)
swift run CSVViewer

# Build release .app bundle
./build.sh
```

The build script creates `CSV Viewer.app` which you can:
- Double-click to run
- Copy to `/Applications/` for permanent installation

## Testing

```bash
swift test
```

## Keyboard Shortcuts

| Shortcut | Action |
|----------|--------|
| Cmd+O | Open file |
| Cmd+T | New tab |
| Cmd+W | Close tab |
| Cmd+1-9 | Select tab |
| Cmd+Shift+[ | Previous tab |
| Cmd+Shift+] | Next tab |
| Cmd++ | Zoom in |
| Cmd+- | Zoom out |
| Cmd+0 | Actual size |
| Cmd+R | Reload |

## Project Structure

```
CSVViewer/
├── App/
│   ├── CSVViewerApp.swift      # Main app entry point
│   └── AppDelegate.swift       # Window and tab management
├── Models/
│   ├── CSVDocument.swift       # Parsed CSV data model
│   └── CSVColumn.swift         # Column metadata
├── ViewModels/
│   └── DocumentState.swift     # Observable document state
├── Views/
│   ├── ContentView.swift       # Main container view
│   ├── TableWebView.swift      # WebKit table renderer
│   ├── EmptyStateView.swift    # Placeholder view
│   └── WindowAccessor.swift    # Window utilities
├── Services/
│   └── CSVParser.swift         # RFC 4180 CSV parser
├── Stores/
│   ├── RecentFilesStore.swift  # Recent files persistence
│   └── OpenFilesStore.swift    # Session state
├── Extensions/
│   ├── URL+Extensions.swift    # URL utilities
│   └── String+CSV.swift        # String helpers
└── Resources/
    ├── table.html              # HTML table template
    ├── table.css               # Table styling
    └── table.js                # Table interactions
```

## License

MIT License
