import SwiftUI

struct CourseSyncButton: View {
    @Environment(AppViewModel.self) private var model
    @Environment(AuthStore.self) private var auth
    @Environment(CourseSyncService.self) private var syncService
    @Environment(ToastCenter.self) private var toast

    var body: some View {
        Button {
            Task { await syncCourses() }
        } label: {
            if syncService.isSyncing {
                ProgressView()
                    .controlSize(.small)
            } else {
                Label("同步课程", systemImage: "arrow.triangle.2.circlepath")
            }
        }
        .disabled(syncService.isSyncing)
        .help("从 Lumen 主 App 同步课程")
        .accessibilityIdentifier("courses.sync")
    }

    @MainActor
    private func syncCourses() async {
        guard auth.isSignedIn else {
            auth.isLoginPresented = true
            return
        }

        do {
            let courses = try await syncService.sync(existing: model.courses)
            model.replaceCourses(courses)
            toast.show("已同步 \(syncService.lastSyncedCount) 门课程")
        } catch let error as APIError {
            if case .unauthorized = error {
                auth.handleUnauthorized()
                toast.show("登录已过期，请重新登录")
            } else {
                toast.show(error.localizedDescription)
            }
        } catch {
            let message = (error as? LocalizedError)?.errorDescription ?? "同步失败，请稍后重试"
            toast.show(message)
        }
    }
}
