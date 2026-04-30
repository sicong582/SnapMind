import SwiftUI
import UIKit

struct RootView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        Group {
            switch model.access {
            case .authorized, .limited:
                MainTabView()
            case .denied:
                accessDenied
            case .notDetermined:
                ProgressView("Checking Photos access…")
            }
        }
        .task {
            await model.refreshAccess()
            if model.access == .notDetermined {
                await model.requestPhotoAccess()
            }
            await model.refreshAccess()
            await model.runInitialScanIfNeeded()
        }
    }

    private var accessDenied: some View {
        VStack(spacing: 20) {
            Image(systemName: "photo.badge.exclamationmark")
                .font(.system(size: 48))
                .foregroundStyle(.secondary)
            Text("Photos access needed")
                .font(.title2.weight(.semibold))
            Text("Open Settings → SnapMind and enable Photos to scan screenshots.")
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
                .padding(.horizontal)
            Button("Open Settings") {
                if let url = URL(string: UIApplication.openSettingsURLString) {
                    UIApplication.shared.open(url)
                }
            }
            .buttonStyle(.borderedProminent)
        }
        .padding(24)
    }
}
