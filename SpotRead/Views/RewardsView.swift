import SwiftUI

struct RewardsView: View {
    @Environment(\.dismiss) private var dismiss
    let onReturnToLibrary: (() -> Void)?

    var body: some View {
        VStack(spacing: 0) {
            Spacer()

            Text("拿獎勵")
                .font(.system(size: 34, weight: .bold))
                .foregroundStyle(.primary)

            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.systemGroupedBackground))
        .ignoresSafeArea(edges: .bottom)
        .safeAreaInset(edge: .bottom) {
            Button("返回主頁") {
                if let onReturnToLibrary {
                    onReturnToLibrary()
                } else {
                    dismiss()
                }
            }
            .font(.headline.weight(.semibold))
            .frame(maxWidth: .infinity)
            .frame(height: 54)
            .buttonStyle(.borderedProminent)
            .tint(.blue)
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
            .background(.ultraThinMaterial)
        }
        .navigationBarBackButtonHidden(true)
        .toolbar(.hidden, for: .navigationBar)
    }
}

struct RewardsView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationStack {
            RewardsView(onReturnToLibrary: nil)
        }
    }
}
