import SwiftUI

struct PlaceholderView: View {
    let title: String
    let detail: String

    var body: some View {
        NavigationStack {
            ContentUnavailableView(title, systemImage: "hammer",
                                   description: Text("Not built yet.\n\(detail)"))
                .navigationTitle(title)
        }
    }
}
