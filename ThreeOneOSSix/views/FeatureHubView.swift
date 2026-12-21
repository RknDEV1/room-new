import SwiftUI

/// The landing page: a local feature hub instead of a remote repository feed.
/// Everything that used to occupy its own tab bar slot (market, sources,
/// installed patches) is reachable from here, keeping the bottom bar at five
/// fixed destinations.
struct FeatureHubView: View {
    @Environment(\.appLanguage) private var language
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @EnvironmentObject private var taskCenter: MigrationTaskCenter
    @AppStorage(AppBannerSelection.storageKey)
    private var selectedBannerIndex = AppBannerSelection.defaultIndex
    // Page-level single entrance: the whole card list fades/slides in once.
    // Per-row @State animations would replay when List recycles rows.
    @State private var entranceShown = false
    let onSelectTab: (AppSection) -> Void
    let onOpenSettings: () -> Void
    let onOpenLogs: () -> Void

    var body: some View {
        NavigationStack {
            List {
                Section {
                    AppCardSurface(padding: 18) {
                        HStack(spacing: 15) {
                            AppLogo(size: 58)
                            VStack(alignment: .leading, spacing: 5) {
                                Text("3106")
                                    .font(.title2.weight(.bold))
                                    .foregroundStyle(.primary)
                                Text(language.text("home.status"))
                                    .font(.subheadline.weight(.medium))
                                    .foregroundStyle(.secondary)
                                Text("\(appVersion)  ·  \(SandboxAccess.backend.displayName)")
                                    .font(.caption.monospaced())
                                    .foregroundStyle(AppTheme.accent)
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.75)
                            }
                            Spacer(minLength: 0)
                        }
                    }
                    .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)

                    AppCardSurface(padding: 0) {
                        AnimatedGIFView(
                            resourceName: AppBannerSelection.resourceName(for: selectedBannerIndex)
                        )
                        .aspectRatio(1.76, contentMode: .fit)
                        .frame(maxWidth: .infinity)
                        .clipShape(
                            RoundedRectangle(
                                cornerRadius: AppTheme.contentCardCornerRadius,
                                style: .continuous
                            )
                        )
                        .accessibilityLabel(
                            String(format: "Animated banner %02d of %02d", AppBannerSelection.normalizedIndex(selectedBannerIndex) + 1, AppBannerSelection.resourceNames.count)
                        )
                        .accessibilityHint("Use the banner button in the navigation bar to change it")
                    }
                    .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
                }

                Section {
                    LabeledContent(language.text("home.version"), value: appVersion)
                    LabeledContent(
                        language.text("home.backend"),
                        value: SandboxAccess.backend.displayName
                    )
                    if SandboxAccess.needsWorseQuery {
                        LabeledContent(
                            language.text("home.app_group"),
                            value: appGroupText
                        )
                        if SandboxAccess.appGroup == nil {
                            Text(language.text("home.app_group_warning"))
                                .font(.caption)
                                .foregroundStyle(.orange)
                        }
                    }
                } header: {
                    sectionHeader("home.status")
                }

                Section {
                    NavigationLink {
                        GestaltCardsView()
                    } label: {
                        card(
                            "home.card.gestalt",
                            detail: "home.card.gestalt_detail",
                            icon: "cpu.fill"
                        )
                    }

                    NavigationLink {
                        KeypadThemeView()
                    } label: {
                        card(
                            "home.card.keypad",
                            detail: "home.card.keypad_detail",
                            icon: "circle.grid.3x3.fill"
                        )
                    }

                    NavigationLink {
                        SupervisedModeView()
                    } label: {
                        card(
                            "home.card.supervised",
                            detail: "home.card.supervised_detail",
                            icon: "checkmark.shield"
                        )
                    }

                    NavigationLink {
                        SystemSettingsView()
                    } label: {
                        card(
                            "home.card.systemsettings",
                            detail: "home.card.systemsettings_detail",
                            icon: "text.bubble"
                        )
                    }

                    NavigationLink {
                        LaunchArtworkView()
                    } label: {
                        card(
                            "home.card.launchartwork",
                            detail: "home.card.launchartwork_detail",
                            icon: "photo.on.rectangle.angled"
                        )
                    }

                    NavigationLink {
                        WallpaperLabView(
                            onOpenSettings: onOpenSettings,
                            onOpenLogs: onOpenLogs
                        )
                    } label: {
                        card(
                            "home.card.wallpapers",
                            detail: "home.card.wallpapers_detail",
                            icon: "photo.on.rectangle.angled"
                        )
                    }
                } header: {
                    sectionHeader("home.section.device")
                }

                Section {
                    NavigationLink {
                        PatchProjectsView(
                            onOpenSettings: onOpenSettings,
                            onOpenLogs: onOpenLogs
                        )
                    } label: {
                        card(
                            "home.card.patches",
                            detail: "home.card.patches_detail",
                            icon: "square.stack.3d.up.fill"
                        )
                    }

                    NavigationLink {
                        RepositoryNewView(
                            onOpenSettings: onOpenSettings,
                            onOpenLogs: onOpenLogs
                        )
                    } label: {
                        card(
                            "home.card.market",
                            detail: "home.card.market_detail",
                            icon: "sparkles"
                        )
                    }

                    NavigationLink {
                        RepositorySourcesView(
                            onOpenSettings: onOpenSettings,
                            onOpenLogs: onOpenLogs
                        )
                    } label: {
                        card(
                            "home.card.sources",
                            detail: "home.card.sources_detail",
                            icon: "shippingbox.fill"
                        )
                    }
                } header: {
                    sectionHeader("home.section.apps")
                }

                Section {
                    Button {
                        onSelectTab(.files)
                    } label: {
                        card(
                            "home.card.files",
                            detail: "home.card.files_detail",
                            icon: "folder.fill"
                        )
                    }
                    .buttonStyle(.plain)

                    Button {
                        onSelectTab(.search)
                    } label: {
                        card(
                            "home.card.search",
                            detail: "home.card.search_detail",
                            icon: "magnifyingglass"
                        )
                    }
                    .buttonStyle(.plain)

                    Button {
                        onSelectTab(.cleaner)
                    } label: {
                        card(
                            "home.card.cleaner",
                            detail: "home.card.cleaner_detail",
                            icon: "sparkles"
                        )
                    }
                    .buttonStyle(.plain)

                    NavigationLink {
                        NotificationSoundView()
                    } label: {
                        card(
                            "home.card.sounds",
                            detail: "home.card.sounds_detail",
                            icon: "speaker.wave.2.fill"
                        )
                    }

                    NavigationLink {
                        BackupCenterView()
                    } label: {
                        card(
                            "home.card.backups",
                            detail: "home.card.backups_detail",
                            icon: "externaldrive.fill"
                        )
                    }

                    NavigationLink {
                        WiFiShareView()
                    } label: {
                        card(
                            "home.card.wifishare",
                            detail: "home.card.wifishare_detail",
                            icon: "wifi"
                        )
                    }

                    NavigationLink {
                        AdCacheBlockerView()
                    } label: {
                        card(
                            "home.card.adlock",
                            detail: "home.card.adlock_detail",
                            icon: "megaphone.fill"
                        )
                    }

                    NavigationLink {
                        AppSaveBackupView()
                    } label: {
                        card(
                            "home.card.savebackups",
                            detail: "home.card.savebackups_detail",
                            icon: "arrow.down.doc.fill"
                        )
                    }

                    NavigationLink {
                        FileReplaceView()
                    } label: {
                        card(
                            "home.card.filereplace",
                            detail: "home.card.filereplace_detail",
                            icon: "arrowshape.replace.forward.fill"
                        )
                    }

                    NavigationLink {
                        MigrationView()
                    } label: {
                        card(
                            "home.card.migration",
                            detail: "home.card.migration_detail",
                            icon: "arrow.left.arrow.right.square.fill"
                        )
                    }
                    .badge(taskCenter.pendingResumes.count)
                } header: {
                    sectionHeader("home.section.data")
                }

                Section {
                    NavigationLink {
                        LogView()
                    } label: {
                        card(
                            "home.card.logs",
                            detail: "home.card.logs_detail",
                            icon: "apple.terminal.fill"
                        )
                    }

                    NavigationLink {
                        AcknowledgementsView()
                    } label: {
                        card(
                            "home.card.ack",
                            detail: "home.card.ack_detail",
                            icon: "heart.text.square.fill"
                        )
                    }

                    RespringButton()

                    Button(action: onOpenSettings) {
                        card(
                            "home.card.settings",
                            detail: "home.card.settings_detail",
                            icon: "gear"
                        )
                    }
                    .buttonStyle(.plain)
                } header: {
                    sectionHeader("home.section.about")
                }
            }
            .listStyle(.insetGrouped)
            .scrollContentBackground(.hidden)
            .background(AppTheme.groupedBackground)
            .tint(AppTheme.accent)
            .navigationTitle(language.text("tab.features"))
            .navigationBarTitleDisplayMode(.inline)
            .opacity(entranceShown ? 1 : 0)
            .offset(y: entranceShown ? 0 : 10)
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
                    AppBannerCycleButton()
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    AppThemeCycleButton()
                }
            }
        }
    }

    private func card(
        _ titleKey: String,
        detail: String,
        icon: String
    ) -> some View {
        AppCardSurface(padding: 12, cornerRadius: AppTheme.contentCardCornerRadius) {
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
            }
        }
        .frame(minHeight: 69, alignment: .leading)
    }

    private func sectionHeader(_ key: String) -> some View {
        Text(language.text(key))
            .font(.system(size: 12, weight: .semibold, design: .rounded))
            .tracking(0.9)
            .foregroundStyle(AppTheme.accent.opacity(0.92))
            .textCase(nil)
            .padding(.top, 6)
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
