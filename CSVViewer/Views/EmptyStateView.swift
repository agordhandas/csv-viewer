import SwiftUI

/// Placeholder view shown when no document is open
struct EmptyStateView: View {
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "doc.text")
                .font(.system(size: 64))
                .foregroundStyle(.tertiary)

            Text("Open a CSV File")
                .font(.title2)
                .foregroundStyle(.secondary)

            Text("Use File → Open or drag a CSV file here")
                .font(.subheadline)
                .foregroundStyle(.tertiary)

            Button("Open File...") {
                NSApp.sendAction(#selector(AppDelegate.openDocument(_:)), to: nil, from: nil)
            }
            .buttonStyle(.borderedProminent)
            .padding(.top, 8)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(nsColor: .windowBackgroundColor))
    }
}

#Preview {
    EmptyStateView()
}
