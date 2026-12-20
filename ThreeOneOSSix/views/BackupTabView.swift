import SwiftUI

/// The backup tab: automatic per-write snapshots, manual backups, full
/// workspace archives and one-tap restore, with a unified activity timeline
/// (WQManager History parity). Snapshot-level flows live in
/// BackupCenterView; save archives in AppSaveBackupView.
struct BackupTabView: View {
    @Environment(\.appLanguage) private var language
    @EnvironmentObject private var taskCenter: MigrationTaskCenter
    private let backupCenter = BackupCenter.shared
    @State private var records: [BackupRecord] = []
    @State private var fullBackups: [FullBackupService.ArchivedBackup] = []
    @State private var saveBackups: [AppSaveBackupService.BackupEntry] = []
    @State private var activity: [ActivityEvent] = []
    @State private var storageUsage: Int64 = 0
    @State private var isBusy = false
    @State private var activeAlert: BackupTabAlert?
    @State private var hasLoaded = false

    var body: some View {
        NavigationStack {
            List {
                migrationSection
                autoBackupSection
                snapshotSection
                fullBackupSection
                saveArchiveSection
                activitySection
            }
            .listStyle(.insetGrouped)
            .scrollContentBackground(.hidden)
            .background(AppTheme.groupedBackground)
            .tint(AppTheme.accent)
            .listRowSeparatorTint(AppTheme.border)
            .navigationTitle(language.text("backup.tab.title"))
            .navigationBarTitleDisplayMode(.inline)
            .refreshable {
                reload()
                taskCenter.refreshPendingResumes()
            }
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Menu {
                        Button {
                            createFullBackup()
                        } label: {
                            Label(language.text("fullbackup.create"), systemImage: "externaldrive.badge.plus")
                        }
                        .disabled(isBusy)
                    } label: {
                        AppToolbarIcon(systemName: "plus")
                    }
                    .accessibilityLabel(language.text("fullbackup.create"))
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    AppThemeCycleButton()
                }
            }
            .alert(item: $activeAlert, content: alertContent)
            .onAppear {
                guard !hasLoaded else { return }
                hasLoaded = true
                reload()
            }
        }
    }

    // MARK: - Sections

    /// Interrupted migrations ("check and continue"), surfaced above the
    /// backup sections — resuming is the most time-sensitive action here.
    @ViewBuilder
    private var migrationSection: some View {
        if !taskCenter.pendingResumes.isEmpty {
            Section {
                ForEach(taskCenter.pendingResumes) { receipt in
                    NavigationLink {
                        MigrationResumeView(receipt: receipt)
                    } label: {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(language.text("migration.resume.pending"))
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(AppTheme.accent)
                            Text("\(receipt.plan.sourceBundleID) → \(receipt.plan.targetBundleID) · \(language.text("migration.mode.\(receipt.plan.mode.rawValue)"))")
                                .font(.caption.monospaced())
                                .foregroundStyle(.secondary)
                                .lineLimit(2)
                        }
                    }
                }
            } header: {
                Text(language.text("migration.section.pending"))
            }
        }
    }

    private var autoBackupSection: some View {
        Section {
            Label(language.text("backup.tab.auto_note"), systemImage: "checkmark.seal")
                .font(.footnote)
                .foregroundStyle(.secondary)
        } header: {
            Label(language.text("backup.tab.auto_header"), systemImage: "arrow.triangle.2.circlepath")
        } footer: {
            Text(language.text("backup.tab.auto_footer"))
        }
    }

    private var snapshotSection: some View {
        Section {
            LabeledContent(language.text("backup.tab.snapshot_count")) {
                Text("\(records.count)")
                    .monospacedDigit()
                    .fontWeight(.semibold)
            }
            LabeledContent(language.text("backup.tab.storage_usage")) {
                Text(ByteCountFormatter.string(fromByteCount: storageUsage, countStyle: .file))
                    .monospacedDigit()
                    .fontWeight(.medium)
            }
            NavigationLink {
                BackupCenterView()
            } label: {
                Label(language.text("backup.tab.manage_snapshots"), systemImage: "list.bullet")
            }
        } header: {
            Label(language.text("backup.tab.snapshots_header"), systemImage: "archivebox")
        }
    }

    private var fullBackupSection: some View {
        Section {
            if fullBackups.isEmpty {
                emptyStatus(
                    "externaldrive",
                    text: language.text("fullbackup.empty")
                )
            }
            ForEach(fullBackups) { backup in
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(backup.createdAt, style: .date)
                            .font(.subheadline.weight(.medium))
                        Text(ByteCountFormatter.string(fromByteCount: backup.sizeBytes, countStyle: .file))
                            .font(.caption2.monospaced())
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    Button {
                        restoreFull(backup)
                    } label: {
                        Image(systemName: "arrow.uturn.backward.circle")
                            .frame(
                                minWidth: AppTheme.minimumTapTarget,
                                minHeight: AppTheme.minimumTapTarget
                            )
                    }
                    .buttonStyle(.borderless)
                    .disabled(isBusy)
                    .accessibilityLabel(language.text("backup.restore"))
                }
                .frame(minHeight: 56)
                .contextMenu {
                    Button(role: .destructive) {
                        FullBackupService.delete(backup)
                        reload()
                    } label: {
                        Label(language.text("common.delete"), systemImage: "trash")
                    }
                }
            }
            Button {
                createFullBackup()
            } label: {
                Label(language.text("fullbackup.create"), systemImage: "externaldrive.badge.plus")
            }
            .disabled(isBusy)
        } header: {
            Label(language.text("fullbackup.header"), systemImage: "externaldrive.badge.timemachine")
        } footer: {
            Text(language.text("fullbackup.footer"))
        }
    }

    private var saveArchiveSection: some View {
        Section {
            if saveBackups.isEmpty {
                emptyStatus("doc", text: language.text("savebackup.empty"))
            }
            ForEach(saveBackups.prefix(5)) { entry in
                VStack(alignment: .leading, spacing: 2) {
                    Text(entry.manifest.appName.isEmpty
                         ? entry.manifest.bundleID : entry.manifest.appName)
                        .font(.subheadline.weight(.medium))
                        .lineLimit(1)
                    Text("\(entry.manifest.bundleID) · \(ByteCountFormatter.string(fromByteCount: entry.sizeBytes, countStyle: .file))")
                        .font(.caption2.monospaced())
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                        .truncationMode(.middle)
                }
                .padding(.vertical, 4)
                .frame(minHeight: 52, alignment: .leading)
            }
            if saveBackups.count > 5 {
                Text(language.text("backup.tab.more_archives", saveBackups.count - 5))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            NavigationLink {
                AppSaveBackupView()
            } label: {
                Label(language.text("savebackup.title"), systemImage: "arrow.down.doc")
            }
        } header: {
            Label(language.text("savebackup.archives_header"), systemImage: "arrow.down.doc.fill")
        }
    }

    private var activitySection: some View {
        Section {
            if activity.isEmpty {
                emptyStatus(
                    "clock.arrow.circlepath",
                    text: language.text("backup.tab.activity_empty")
                )
            }
            ForEach(activity.prefix(20)) { event in
                HStack(spacing: 10) {
                    Image(systemName: icon(for: event.kind))
                        .font(.system(size: 15, weight: .medium))
                        .foregroundStyle(tint(for: event.kind))
                        .frame(width: 34, height: 34)
                        .background(
                            tint(for: event.kind).opacity(0.12),
                            in: RoundedRectangle(cornerRadius: 10, style: .continuous)
                        )
                    VStack(alignment: .leading, spacing: 1) {
                        Text(language.text("activity.kind.\(event.kind.rawValue)"))
                            .font(.subheadline.weight(.medium))
                        Text(event.detail)
                            .font(.caption2.monospaced())
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                            .truncationMode(.middle)
                    }
                    Spacer()
                    Text(event.date, format: .relative(presentation: .named))
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
                .frame(minHeight: 52)
            }
        } header: {
            Label(language.text("backup.tab.activity_header"), systemImage: "clock.arrow.circlepath")
        }
    }

    // MARK: - Helpers

    private func emptyStatus(_ systemName: String, text: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: systemName)
                .font(.system(size: 16, weight: .medium))
                .foregroundStyle(AppTheme.accent)
                .frame(width: 32, height: 32)
                .background(
                    AppTheme.accent.opacity(0.10),
                    in: RoundedRectangle(cornerRadius: 9, style: .continuous)
                )
                .accessibilityHidden(true)
            Text(text)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.vertical, 6)
        .frame(
            maxWidth: .infinity,
            minHeight: AppTheme.minimumTapTarget,
            alignment: .leading
        )
        .accessibilityElement(children: .combine)
    }

    private func icon(for kind: ActivityEvent.Kind) -> String {
        switch kind {
        case .backup: return "arrow.down.doc"
        case .restore: return "arrow.uturn.backward.circle"
        case .clean: return "sparkles"
        case .write: return "pencil.and.outline"
        }
    }

    private func tint(for kind: ActivityEvent.Kind) -> Color {
        switch kind {
        case .backup: return .blue
        case .restore: return AppTheme.accent
        case .clean: return .green
        case .write: return .orange
        }
    }

    // MARK: - Actions

    private func reload() {
        DispatchQueue.global(qos: .userInitiated).async {
            let loadedRecords = backupCenter.records()
            let loadedUsage = backupCenter.storageUsage()
            let loadedFull = FullBackupService.listBackups()
            let loadedSaves = AppSaveBackupService.listBackups()
            let loadedActivity = ActivityHistory.load()
            DispatchQueue.main.async {
                records = loadedRecords
                storageUsage = loadedUsage
                fullBackups = loadedFull
                saveBackups = loadedSaves
                activity = loadedActivity
            }
        }
    }

    private func createFullBackup() {
        isBusy = true
        DispatchQueue.global(qos: .userInitiated).async {
            do {
                let url = try FullBackupService.createFullBackup()
                ActivityHistory.log(
                    .backup,
                    feature: "fullbackup",
                    url.lastPathComponent
                )
                DispatchQueue.main.async {
                    isBusy = false
                    reload()
                }
            } catch {
                DispatchQueue.main.async {
                    isBusy = false
                    SoundEffects.play(.failure)
                    activeAlert = .message(language.errorText(error))
                }
            }
        }
    }

    private func restoreFull(_ backup: FullBackupService.ArchivedBackup) {
        isBusy = true
        DispatchQueue.global(qos: .userInitiated).async {
            do {
                try FullBackupService.restore(backup)
                ActivityHistory.log(
                    .restore,
                    feature: "fullbackup",
                    backup.fileURL.lastPathComponent
                )
                DispatchQueue.main.async {
                    isBusy = false
                    activeAlert = .message(language.text("fullbackup.restore_done"))
                    reload()
                }
            } catch {
                DispatchQueue.main.async {
                    isBusy = false
                    SoundEffects.play(.failure)
                    activeAlert = .message(language.errorText(error))
                }
            }
        }
    }

    private func alertContent(for alert: BackupTabAlert) -> Alert {
        Alert(
            title: Text(language.text("backup.tab.title")),
            message: Text(alert.message),
            dismissButton: .default(Text(language.text("common.ok")))
        )
    }
}

enum BackupTabAlert: Identifiable {
    case message(String)

    var message: String {
        if case .message(let text) = self { return text }
        return ""
    }

    var id: String { "backuptab-\(message)" }
}
