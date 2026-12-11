import SwiftUI

struct AppRootView: View {
    @AppStorage(PreferenceKeys.appearanceMode)
    private var appearanceModeRaw = PreferenceKeys.defaultAppearance

    @AppStorage(PreferenceKeys.materialStyle)
    private var materialStyleRaw = PreferenceKeys.defaultMaterial

    @AppStorage(PreferenceKeys.accentColorHex)
    private var accentColorHex = PreferenceKeys.defaultAccentHex

    @SceneStorage(PreferenceKeys.selectedSection)
    private var selectedSectionRaw = AppSection.home.rawValue

    @SceneStorage(PreferenceKeys.lastWorkspaceSection)
    private var lastWorkspaceSectionRaw = AppSection.home.rawValue

    @AppStorage(PreferenceKeys.defaultLandingPage)
    private var defaultLandingPageRaw = PreferenceKeys.defaultLandingPageValue

    @AppStorage(PreferenceKeys.autoLock)
    private var autoLockRaw = PreferenceKeys.defaultAutoLock

    @State private var columnVisibility: NavigationSplitViewVisibility = .all
    @State private var viewModel = AppViewModel(data: MockData.snapshot())
    @State private var toast = ToastCenter()
    @State private var authStore = AuthStore()
    @State private var courseSyncService = CourseSyncService()
    @StateObject private var writingRouter = WritingRouter()
    @State private var isSearchPresented = false
    @State private var isAccountPresented = false
    @EnvironmentObject private var sessionState: SessionState

    private var appearance: AppearanceMode {
        AppearanceMode(rawValue: appearanceModeRaw) ?? .system
    }

    private var material: MaterialStyle {
        MaterialStyle(rawValue: materialStyleRaw) ?? .glass
    }

    private var accent: Color {
        Color(hex: accentColorHex)
    }

    private var selectedSection: AppSection {
        AppSection(rawValue: selectedSectionRaw) ?? .home
    }

    private var defaultLandingPage: DefaultLandingPage {
        DefaultLandingPage(rawValue: defaultLandingPageRaw) ?? .home
    }

    private var autoLock: AutoLockOption {
        AutoLockOption(rawValue: autoLockRaw) ?? .system
    }

    private var selection: Binding<AppSection?> {
        Binding(
            get: { AppSection(rawValue: selectedSectionRaw) ?? .home },
            set: { newValue in
                if let newValue {
                    selectedSectionRaw = newValue.rawValue
                }
            }
        )
    }

    private var writingLaunch: Binding<WritingLaunch?> {
        Binding(
            get: { writingRouter.launch },
            set: { writingRouter.launch = $0 }
        )
    }

    private var loginPresentation: Binding<Bool> {
        Binding(
            get: { authStore.isLoginPresented },
            set: { authStore.isLoginPresented = $0 }
        )
    }

    var body: some View {
        NavigationSplitView(columnVisibility: $columnVisibility) {
            SidebarView(selection: selection, onAccountTap: handleAccountTap)
        } detail: {
            NavigationStack {
                destination
            }
            .id(selectedSection)
            .background {
                AppBackground(accent: accent)
            }
            .toolbar {
                globalToolbar
            }
        }
        .navigationSplitViewStyle(.balanced)
        .toastOverlay()
        .fullScreenCover(
            item: writingLaunch,
            onDismiss: { writingRouter.launch = nil }
        ) { launch in
            WritingView(
                documents: launch.documents,
                preferredDocumentID: launch.preferredDocumentID,
                preferredPage: launch.preferredPage
            )
            .environmentObject(sessionState)
            .preferredColorScheme(appearance.colorScheme)
        }
        .sheet(isPresented: $isSearchPresented) {
            GlobalSearchView()
                .environment(viewModel)
                .environment(toast)
                .environmentObject(writingRouter)
                .environmentObject(sessionState)
                .environment(\.materialStyle, material)
                .environment(\.lumenAccent, accent)
                .tint(accent)
                .preferredColorScheme(appearance.colorScheme)
                .presentationDragIndicator(.visible)
        }
        .sheet(isPresented: $isAccountPresented) {
            NavigationStack {
                AccountView()
                    .toolbar {
                        ToolbarItem(placement: .cancellationAction) {
                            Button("关闭") {
                                isAccountPresented = false
                            }
                        }
                    }
            }
            .environment(viewModel)
            .environment(toast)
            .environment(authStore)
            .environment(courseSyncService)
            .environment(\.materialStyle, material)
            .environment(\.lumenAccent, accent)
            .tint(accent)
            .preferredColorScheme(appearance.colorScheme)
            .presentationDetents([.medium, .large])
            .presentationDragIndicator(.visible)
        }
        .sheet(isPresented: loginPresentation) {
            NavigationStack {
                LoginView()
            }
            .environment(authStore)
            .environment(\.materialStyle, material)
            .environment(\.lumenAccent, accent)
            .tint(accent)
            .preferredColorScheme(appearance.colorScheme)
            .presentationDetents([.medium, .large])
            .presentationDragIndicator(.visible)
        }
        .environment(viewModel)
        .environment(toast)
        .environment(authStore)
        .environment(courseSyncService)
        .environmentObject(writingRouter)
        .environment(\.materialStyle, material)
        .environment(\.lumenAccent, accent)
        .tint(accent)
        .preferredColorScheme(appearance.colorScheme)
        .onAppear {
            applyLaunchPreferences()
        }
        .onChange(of: selectedSectionRaw) { _, newValue in
            if newValue != AppSection.settings.rawValue {
                lastWorkspaceSectionRaw = newValue
            }
        }
        .onChange(of: autoLockRaw) { _, _ in
            AutoLockController.apply(autoLock)
        }
    }

    private func applyLaunchPreferences() {
        AutoLockController.apply(autoLock)

        switch defaultLandingPage {
        case .home:
            selectedSectionRaw = AppSection.home.rawValue
        case .lastDocument:
            if AppSection(rawValue: lastWorkspaceSectionRaw) != nil,
               lastWorkspaceSectionRaw != AppSection.settings.rawValue {
                selectedSectionRaw = lastWorkspaceSectionRaw
            }
        }
    }

    private func handleAccountTap() {
        if authStore.isSignedIn {
            isAccountPresented = true
        } else {
            authStore.isLoginPresented = true
        }
    }

    @ViewBuilder
    private var destination: some View {
        switch selectedSection {
        case .home:
            HomeView { section in
                selectedSectionRaw = section.rawValue
            }
        case .courses:
            CoursesView()
        case .classFlow:
            ClassFlowView()
        case .folders:
            FoldersView()
        case .notes:
            StandaloneNotesView()
        case .settings:
            SettingsView()
        }
    }

    @ToolbarContentBuilder
    private var globalToolbar: some ToolbarContent {
        ToolbarItemGroup(placement: .topBarTrailing) {
            Button {
                isSearchPresented = true
            } label: {
                Label("搜索", systemImage: "magnifyingglass")
            }
            .help("搜索")

            Button {
                toast.show("导入功能开发中")
            } label: {
                Label("导入", systemImage: "square.and.arrow.down")
            }
            .help("导入")

            Button {
                handleAccountTap()
            } label: {
                Label("账户", systemImage: "person.crop.circle")
            }
            .help("账户")
        }
    }
}

#Preview {
    AppRootView()
        .environmentObject(SessionState())
        .environment(AuthStore())
        .environment(CourseSyncService())
}
