import SwiftUI

/// Landing page built from the destination app's existing routes and state,
/// presented as a custom glass dashboard instead of a system-grouped List.
struct FeatureHubView: View {
    @Environment(\.appLanguage) private var language
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @EnvironmentObject private var taskCenter: MigrationTaskCenter
    @AppStorage(AppBannerSelection.storageKey)
    private var selectedBannerIndex = AppBannerSelection.defaultIndex
    @State private var entranceShown = false

    let onSelectTab: (AppSection) -> Void
    let onOpenSettings: () -> Void
    let onOpenLogs: () -> Void

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 21) {
                    identityCard
                    animatedBanner

                    featureSection("home.status") {
                        statusCard
                    }

                    featureSection("home.section.device") {
                        VStack(spacing: 10) {
                            navigationCard("home.card.gestalt", detail: "home.card.gestalt_detail", icon: "cpu.fill") {
                                GestaltCardsView()
                            }
                            navigationCard("home.card.keypad", detail: "home.card.keypad_detail", icon: "circle.grid.3x3.fill") {
                                KeypadThemeView()
                            }
                            navigationCard("home.card.supervised", detail: "home.card.supervised_detail", icon: "checkmark.shield") {
                                SupervisedModeView()
                            }
                            navigationCard("home.card.systemsettings", detail: "home.card.systemsettings_detail", icon: "text.bubble") {
                                SystemSettingsView()
                            }
                            navigationCard("home.card.launchartwork", detail: "home.card.launchartwork_detail", icon: "photo.on.rectangle.angled") {
                                LaunchArtworkView()
                            }
                            navigationCard("home.card.wallpapers", detail: "home.card.wallpapers_detail", icon: "photo.on.rectangle.angled") {
                                WallpaperLabView(onOpenSettings: onOpenSettings, onOpenLogs: onOpenLogs)
                            }
                        }
                    }

                    featureSection("home.section.apps") {
                        VStack(spacing: 10) {
                            navigationCard("home.card.patches", detail: "home.card.patches_detail", icon: "square.stack.3d.up.fill") {
                                PatchProjectsView(onOpenSettings: onOpenSettings, onOpenLogs: onOpenLogs)
                            }
                            navigationCard("home.card.market", detail: "home.card.market_detail", icon: "sparkles") {
                                RepositoryNewView(onOpenSettings: onOpenSettings, onOpenLogs: onOpenLogs)
                            }
                            navigationCard("home.card.sources", detail: "home.card.sources_detail", icon: "shippingbox.fill") {
                                RepositorySourcesView(onOpenSettings: onOpenSettings, onOpenLogs: onOpenLogs)
                            }
                        }
                    }

                    featureSection("home.section.data") {
                        VStack(spacing: 10) {
                            actionCard("home.card.files", detail: "home.card.files_detail", icon: "folder.fill") {
                                onSelectTab(.files)
                            }
                            actionCard("home.card.search", detail: "home.card.search_detail", icon: "magnifyingglass") {
                                onSelectTab(.search)
                            }
                            actionCard("home.card.cleaner", detail: "home.card.cleaner_detail", icon: "sparkles") {
                                onSelectTab(.cleaner)
                            }
                            navigationCard("home.card.sounds", detail: "home.card.sounds_detail", icon: "speaker.wave.2.fill") {
                                NotificationSoundView()
                            }
                            navigationCard("home.card.backups", detail: "home.card.backups_detail", icon: "externaldrive.fill") {
                                BackupCenterView()
                            }
                            navigationCard("home.card.wifishare", detail: "home.card.wifishare_detail", icon: "wifi") {
                                WiFiShareView()
                            }
                            navigationCard("home.card.adlock", detail: "home.card.adlock_detail", icon: "megaphone.fill") {
                                AdCacheBlockerView()
                            }
                            navigationCard("home.card.savebackups", detail: "home.card.savebackups_detail", icon: "arrow.down.doc.fill") {
                                AppSaveBackupView()
                            }
                            navigationCard("home.card.filereplace", detail: "home.card.filereplace_detail", icon: "arrowshape.replace.forward.fill") {
                                FileReplaceView()
                            }
                            NavigationLink {
                                MigrationView()
                            } label: {
                                card("home.card.migration", detail: "home.card.migration_detail", icon: "arrow.left.arrow.right.square.fill")
                                    .overlay(alignment: .topTrailing) {
                                        if taskCenter.pendingResumes.count > 0 {
                                            Text("\(taskCenter.pendingResumes.count)")
                                                .font(.caption2.weight(.bold))
                                                .foregroundStyle(.white)
                                                .padding(.horizontal, 7)
                                                .padding(.vertical, 4)
                                                .background(AppTheme.secondaryAccent, in: Capsule())
                                                .padding(9)
                                        }
                                    }
                            }
                            .buttonStyle(AppPressableStyle())
                        }
                    }

                    featureSection("home.section.about") {
                        VStack(spacing: 10) {
                            navigationCard("home.card.logs", detail: "home.card.logs_detail", icon: "apple.terminal.fill") {
                                LogView()
                            }
                            navigationCard("home.card.ack", detail: "home.card.ack_detail", icon: "heart.text.square.fill") {
                                AcknowledgementsView()
                            }
                            AppCardSurface(padding: 12) {
                                RespringButton()
                                    .frame(maxWidth: .infinity, alignment: .leading)
                            }
                            .buttonStyle(AppPressableStyle())
                            .accessibilityElement(children: .contain)
                            actionCard("home.card.settings", detail: "home.card.settings_detail", icon: "gear") {
                                onOpenSettings()
                            }
                        }
                    }
                }
                .padding(.horizontal, AppTheme.pageInset)
                .padding(.top, 9)
                .padding(.bottom, 28)
                .frame(maxWidth: 760)
                .frame(maxWidth: .infinity)
                .opacity(entranceShown ? 1 : 0)
                .offset(y: entranceShown ? 0 : 10)
            }
            .scrollIndicators(.hidden)
            .background(AppTheme.groupedBackground.ignoresSafeArea())
            .tint(AppTheme.accent)
            .navigationTitle(language.text("tab.features"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(.hidden, for: .navigationBar)
            .onAppear {
                guard !entranceShown, !reduceMotion else {
                    entranceShown = true
                    taskCenter.refreshPendingResumes()
                    return
                }
                withAnimation(.easeOut(duration: 0.3)) {
                    entranceShown = true
                }
                taskCenter.refreshPendingResumes()
            }
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    utilityMenu
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    AppBannerPickerButton()
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    AppThemeCycleButton()
                }
            }
        }
    }

    private var identityCard: some View {
        AppCardSurface(padding: 17, cornerRadius: 24) {
            HStack(spacing: 14) {
                AppLogo(size: 54)
                VStack(alignment: .leading, spacing: 5) {
                    HStack(spacing: 8) {
                        Text("3106")
                            .font(.system(.title3, design: .rounded).weight(.bold))
                            .foregroundStyle(.primary)
                        Circle()
                            .fill(Color.green)
                            .frame(width: 7, height: 7)
                            .shadow(color: .green.opacity(0.65), radius: 5)
                        Text(language.text("home.status"))
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.secondary)
                    }
                    Text("\(appVersion)  ·  \(SandboxAccess.backend.displayName)")
                        .font(.caption.monospaced())
                        .foregroundStyle(AppTheme.accent)
                        .lineLimit(1)
                        .minimumScaleFactor(0.72)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(AppTheme.accent.opacity(0.8))
                    .padding(10)
                    .background(AppTheme.accent.opacity(0.12), in: Circle())
                    .accessibilityHidden(true)
            }
        }
    }

    private var animatedBanner: some View {
        AppBannerPanel(cornerRadius: 26) {
            GeometryReader { geometry in
                ZStack(alignment: .bottomLeading) {
                    AnimatedGIFView(
                        resourceName: AppBannerSelection.resourceName(for: selectedBannerIndex),
                        maximumPixelSize: 1280
                    )
                    .frame(width: geometry.size.width, height: geometry.size.height)
                    .clipped()

                    HStack(alignment: .bottom, spacing: 12) {
                        VStack(alignment: .leading, spacing: 3) {
                            Text(language.text("tab.features"))
                                .font(.system(size: 11, weight: .heavy, design: .rounded))
                                .tracking(1.4)
                            Text(language.text("home.status"))
                                .font(.caption.weight(.medium))
                                .opacity(0.84)
                        }
                        .foregroundStyle(.white)
                        .shadow(color: .black.opacity(0.6), radius: 6, y: 2)

                        Spacer(minLength: 4)

                        HStack(spacing: 5) {
                            ForEach(AppBannerSelection.resourceNames.indices, id: \.self) { index in
                                Capsule()
                                    .fill(Color.white.opacity(index == AppBannerSelection.normalizedIndex(selectedBannerIndex) ? 0.96 : 0.48))
                                    .frame(width: index == AppBannerSelection.normalizedIndex(selectedBannerIndex) ? 16 : 5, height: 5)
                            }
                        }
                        .padding(.bottom, 5)
                        .accessibilityHidden(true)
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 13)
                }
                .frame(width: geometry.size.width, height: geometry.size.height)
                .animation(.easeInOut(duration: 0.24), value: selectedBannerIndex)
            }
            .aspectRatio(2.05, contentMode: .fit)
            .accessibilityElement(children: .combine)
            .accessibilityLabel(language.text("home.banner.number", Int32(AppBannerSelection.normalizedIndex(selectedBannerIndex) + 1)))
            .accessibilityHint(language.text("home.banner.select_hint"))
        }
    }

    private var statusCard: some View {
        VStack(spacing: 0) {
            LabeledContent(language.text("home.version"), value: appVersion)
                .padding(.vertical, 8)
            Divider().overlay(AppTheme.border)
            LabeledContent(language.text("home.backend"), value: SandboxAccess.backend.displayName)
                .padding(.vertical, 8)
            if SandboxAccess.needsWorseQuery {
                Divider().overlay(AppTheme.border)
                LabeledContent(language.text("home.app_group"), value: appGroupText)
                    .padding(.vertical, 8)
                if SandboxAccess.appGroup == nil {
                    Label(language.text("home.app_group_warning"), systemImage: "exclamationmark.triangle.fill")
                        .font(.caption)
                        .foregroundStyle(.orange)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.top, 8)
                }
            }
        }
        .font(.subheadline)
        .padding(.horizontal, 16)
        .padding(.vertical, 7)
        .background { AppGlassBackground(cornerRadius: 21, tint: AppTheme.accent) }
        .overlay { AppCardBorder(cornerRadius: 21) }
        .shadow(color: Color.black.opacity(0.25), radius: 14, y: 6)
    }

    private func featureSection<Content: View>(
        _ key: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionHeader(key)
            content()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func navigationCard<Destination: View>(
        _ titleKey: String,
        detail: String,
        icon: String,
        @ViewBuilder destination: () -> Destination
    ) -> some View {
        NavigationLink {
            destination()
        } label: {
            card(titleKey, detail: detail, icon: icon)
        }
        .buttonStyle(AppPressableStyle())
    }

    private func actionCard(
        _ titleKey: String,
        detail: String,
        icon: String,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            card(titleKey, detail: detail, icon: icon)
        }
        .buttonStyle(AppPressableStyle())
    }

    private func card(
        _ titleKey: String,
        detail: String,
        icon: String
    ) -> some View {
        AppCardSurface(padding: 12, cornerRadius: 19) {
            HStack(spacing: 13) {
                AppRowIcon(systemName: icon, symbolSize: 18, frameSize: 42)
                VStack(alignment: .leading, spacing: 3) {
                    Text(language.text(titleKey))
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.primary)
                    Text(language.text(detail))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                Image(systemName: "chevron.right")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(AppTheme.accent.opacity(0.78))
                    .accessibilityHidden(true)
            }
        }
        .frame(minHeight: 69, alignment: .leading)
        .contentShape(RoundedRectangle(cornerRadius: 19, style: .continuous))
    }

    private func sectionHeader(_ key: String) -> some View {
        HStack(spacing: 8) {
            Capsule()
                .fill(LinearGradient(colors: [AppTheme.accent, AppTheme.secondaryAccent.opacity(0.75)], startPoint: .top, endPoint: .bottom))
                .frame(width: 3, height: 16)
            Text(language.text(key))
                .font(.system(size: 12, weight: .bold, design: .rounded))
                .tracking(1.0)
                .foregroundStyle(AppTheme.accent.opacity(0.96))
                .textCase(nil)
        }
        .padding(.top, 2)
        .padding(.leading, 2)
        .accessibilityAddTraits(.isHeader)
    }

    private var utilityMenu: some View {
        Menu {
            Button(action: onOpenSettings) {
                Label(language.text("settings.title"), systemImage: "gearshape")
            }
            Button(action: onOpenLogs) {
                Label(language.text("accessibility.open_logs"), systemImage: "apple.terminal")
            }
        } label: {
            AppToolbarIcon(systemName: "gearshape")
        }
        .accessibilityLabel(language.text("accessibility.open_settings"))
    }

    private var appVersion: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "?"
    }

    private var appGroupText: String {
        SandboxAccess.appGroup ?? language.text("home.app_group_missing")
    }
}
