import SwiftUI

/// Main container view for the CSV document
struct ContentView: View {
    @Bindable var documentState: DocumentState

    var body: some View {
        Group {
            if documentState.isLoading {
                ProgressView("Loading...")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if let error = documentState.errorMessage {
                ErrorView(message: error, onRetry: documentState.reload)
            } else if documentState.hasContent {
                TableWebView(
                    document: documentState.csvDocument,
                    zoomLevel: documentState.zoomLevel,
                    reloadToken: documentState.reloadToken
                )
            } else {
                EmptyStateView()
            }
        }
        .frame(minWidth: 400, minHeight: 300)
        .background(Color(nsColor: .windowBackgroundColor))
        .onDrop(of: [.fileURL], isTargeted: nil) { providers in
            handleDrop(providers: providers)
        }
    }

    private func handleDrop(providers: [NSItemProvider]) -> Bool {
        guard let provider = providers.first else { return false }

        _ = provider.loadObject(ofClass: URL.self) { url, error in
            guard let url = url, error == nil else { return }

            if url.pathExtension.lowercased() == "csv" {
                Task { @MainActor in
                    documentState.fileURL = url
                    documentState.loadDocument()
                }
            }
        }

        return true
    }
}

/// Error display view
struct ErrorView: View {
    let message: String
    let onRetry: () -> Void

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "exclamationmark.triangle")
                .font(.system(size: 48))
                .foregroundStyle(.red)

            Text("Error Loading File")
                .font(.title2)

            Text(message)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)

            Button("Try Again", action: onRetry)
                .buttonStyle(.borderedProminent)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(nsColor: .windowBackgroundColor))
    }
}
