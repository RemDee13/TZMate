//
//  TZ Mate
//  Copyright (c) 2026 Anton Pavlov
//  GitHub: https://github.com/RemDee13
//  Licensed under the MIT License.
//

import AppKit
import SwiftUI
import WidgetKit

struct SettingsView: View {
    @EnvironmentObject private var appState: AppState
    @State private var widgetDiagnostics = WidgetDiagnostics.empty
    @State private var widgetDiagnosticsMessage: String?
    @State private var didLoadWidgetDiagnostics = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                defaultTimeZoneSection
                preferencesSection
                updatesSection
                launchAtLoginSection
                widgetDiagnosticsSection
                appLifecycleSection
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .task {
            guard !didLoadWidgetDiagnostics else {
                return
            }

            didLoadWidgetDiagnostics = true
            refreshWidgetDiagnostics()
        }
    }

    private var defaultTimeZoneSection: some View {
        SectionCardView {
            VStack(alignment: .leading, spacing: 8) {
                Text("Default Time Zone")
                    .font(.headline)

                VStack(alignment: .leading, spacing: 4) {
                    Text(defaultLocationText)
                        .font(.body.weight(.medium))

                    Text(appState.settings.defaultTimeZoneIdentifier)
                        .font(.callout)
                        .foregroundStyle(.secondary)
                }
            }
        }
    }

    private var preferencesSection: some View {
        SectionCardView {
            VStack(alignment: .leading, spacing: 14) {
                Picker("Time format", selection: binding(for: \.timeFormat)) {
                    ForEach(TimeFormat.allCases) { format in
                        Text(format.displayName)
                            .tag(format)
                    }
                }

                Picker("Theme", selection: binding(for: \.theme)) {
                    ForEach(AppTheme.allCases) { theme in
                        Text(theme.displayName)
                            .tag(theme)
                    }
                }

                Toggle("Show time in menu bar", isOn: binding(for: \.showTimeInMenuBar))
            }
        }
    }

    private var updatesSection: some View {
        SectionCardView {
            VStack(alignment: .leading, spacing: 12) {
                Text("Updates")
                    .font(.headline)

                Button {
                    appState.checkForUpdates()
                } label: {
                    Label("Check for Updates…", systemImage: "arrow.down.circle")
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.small)

                Toggle("Automatically Check for Updates", isOn: automaticallyChecksForUpdatesBinding)

                Text("TZ Mate can check for new GitHub Releases when updates are configured.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }

    private var launchAtLoginSection: some View {
        SectionCardView {
            VStack(alignment: .leading, spacing: 8) {
                Toggle("Launch at Login", isOn: launchAtLoginBinding)

                Text("Open TZ Mate automatically when you sign in.")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                if let errorMessage = appState.launchAtLoginErrorMessage {
                    Text(errorMessage)
                        .font(.caption)
                        .foregroundStyle(.red)
                }
            }
        }
    }

    private var appLifecycleSection: some View {
        SectionCardView {
            VStack(alignment: .leading, spacing: 10) {
                Text("App")
                    .font(.headline)

                Text("Close TZ Mate from the menu bar when you no longer need it.")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                Button(role: .destructive) {
                    appState.quitApplication()
                } label: {
                    Label("Quit TZ Mate", systemImage: "power")
                }
                .buttonStyle(.bordered)
                .controlSize(.small)
            }
        }
    }

    private var widgetDiagnosticsSection: some View {
        SectionCardView {
            VStack(alignment: .leading, spacing: 12) {
                Text("Widget Diagnostics")
                    .font(.headline)

                VStack(alignment: .leading, spacing: 6) {
                    diagnosticRow("App Group", widgetDiagnostics.appGroupIdentifier)
                    diagnosticRow(
                        "Shared storage",
                        widgetDiagnostics.sharedDefaultsAvailable ? "Available" : "Not available"
                    )
                    diagnosticRow(
                        "App Group container",
                        widgetDiagnostics.appGroupContainerAvailable ? "Available" : "Not available"
                    )
                    diagnosticRow("Container path", widgetDiagnostics.appGroupContainerPath ?? "nil")
                    diagnosticRow(
                        "Shared file",
                        widgetDiagnostics.sharedFileExists ? "Exists" : "Missing"
                    )
                    diagnosticRow("Shared file contacts", "\(widgetDiagnostics.sharedFileContactsCount)")
                    diagnosticRow("Shared file favorites", "\(widgetDiagnostics.sharedFileFavoritesCount)")
                    diagnosticRow("Shared file bytes", "\(widgetDiagnostics.sharedFileByteCount)")
                    diagnosticRow(
                        "Shared file readable",
                        widgetDiagnostics.sharedFileReadable ? "Yes" : "No"
                    )
                    diagnosticRow(
                        "Shared file permissions",
                        widgetDiagnostics.sharedFilePOSIXPermissions ?? "nil"
                    )
                    diagnosticRow("Shared file owner", widgetDiagnostics.sharedFileOwner ?? "nil")
                    diagnosticRow("Shared file group", widgetDiagnostics.sharedFileGroup ?? "nil")
                    diagnosticRow("Shared file read", widgetDiagnostics.sharedFileReadMethod ?? "None")
                    diagnosticRow("Shared file direct error", widgetDiagnostics.sharedFileDirectReadErrorDescription ?? "None")
                    diagnosticRow("Shared file coordinated error", widgetDiagnostics.sharedFileCoordinatedReadErrorDescription ?? "None")
                    diagnosticRow("Shared file path", widgetDiagnostics.sharedFilePath ?? "nil")
                    diagnosticRow("Last write path", widgetDiagnostics.sharedFileAttemptedWritePath ?? "None")
                    diagnosticRow(
                        "Atomic write error",
                        widgetDiagnostics.sharedFileAtomicWriteErrorDescription ?? "None"
                    )
                    diagnosticRow(
                        "Fallback write error",
                        widgetDiagnostics.sharedFileFallbackWriteErrorDescription ?? "None"
                    )
                    diagnosticRow(
                        "Backup file",
                        widgetDiagnostics.backupFileExists ? "Exists" : "Missing"
                    )
                    diagnosticRow(
                        "Backup file readable",
                        widgetDiagnostics.backupFileReadable ? "Yes" : "No"
                    )
                    diagnosticRow(
                        "Backup file permissions",
                        widgetDiagnostics.backupFilePOSIXPermissions ?? "nil"
                    )
                    diagnosticRow("Backup file contacts", "\(widgetDiagnostics.backupFileContactsCount)")
                    diagnosticRow("Backup file bytes", "\(widgetDiagnostics.backupFileByteCount)")
                    diagnosticRow("Backup file read", widgetDiagnostics.backupFileReadMethod ?? "None")
                    diagnosticRow("Backup file direct error", widgetDiagnostics.backupFileDirectReadErrorDescription ?? "None")
                    diagnosticRow("Backup file coordinated error", widgetDiagnostics.backupFileCoordinatedReadErrorDescription ?? "None")
                    diagnosticRow("Backup file path", widgetDiagnostics.backupFilePath ?? "nil")
                    diagnosticRow(
                        "Probe file",
                        widgetDiagnostics.probeFileExists ? "Exists" : "Missing"
                    )
                    diagnosticRow(
                        "Probe readable",
                        widgetDiagnostics.probeFileReadable ? "Yes" : "No"
                    )
                    diagnosticRow("Probe contents", widgetDiagnostics.probeFileContents ?? "nil")
                    diagnosticRow("Probe read", widgetDiagnostics.probeFileReadMethod ?? "None")
                    diagnosticRow("Probe error", widgetDiagnostics.probeFileErrorDescription ?? "None")
                    diagnosticRow("Probe bytes", "\(widgetDiagnostics.probeFileByteCount)")
                    diagnosticRow("Probe path", widgetDiagnostics.probeFilePath ?? "nil")
                    diagnosticRow(
                        "Shared raw data",
                        widgetDiagnostics.sharedContactsRawDataExists ? "Yes" : "No"
                    )
                    diagnosticRow("Shared contacts", "\(widgetDiagnostics.sharedContactsCount)")
                    diagnosticRow("Shared favorites", "\(widgetDiagnostics.sharedFavoritesCount)")
                    diagnosticRow(
                        "Standard raw data",
                        widgetDiagnostics.standardContactsRawDataExists ? "Yes" : "No"
                    )
                    diagnosticRow("Standard contacts", "\(widgetDiagnostics.standardContactsCount)")
                    diagnosticRow(
                        "Migration needed",
                        widgetDiagnostics.migrationNeeded ? "Yes" : "No"
                    )
                    diagnosticRow("Storage key", widgetDiagnostics.contactsStorageKey)
                }

                VStack(alignment: .leading, spacing: 8) {
                    HStack(spacing: 8) {
                        Button("Refresh Diagnostics") {
                            refreshWidgetDiagnostics()
                        }

                        Button("Reload Widget") {
                            reloadWidget()
                        }
                    }

                    Button("Copy Diagnostics") {
                        copyWidgetDiagnosticsToPasteboard()
                    }

                    Button("Migrate Contacts to Shared Storage") {
                        migrateContactsToSharedStorage()
                    }
                    .disabled(!widgetDiagnostics.migrationNeeded)
                    .help("Copies contacts from standard local storage into the App Group store without deleting anything.")

                    Button("Repair Widget Storage") {
                        repairWidgetStorage()
                    }
                    .help("Writes the currently loaded contacts directly into the App Group store and reloads the widget.")
                }
                .buttonStyle(.bordered)
                .controlSize(.small)

                if let message = widgetDiagnosticsMessage {
                    Text(message)
                        .font(.caption)
                        .foregroundStyle(message.contains("not available") ? .red : .secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }

                Text("Diagnostics show counts only. Contact names are not included.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }

    private var defaultLocationText: String {
        let settings = appState.settings

        if settings.defaultCountryCode.isEmpty {
            return "\(settings.defaultCity), \(settings.defaultCountryName)"
        }

        return "\(settings.defaultCity), \(settings.defaultCountryName) (\(settings.defaultCountryCode))"
    }

    private func diagnosticRow(_ title: String, _ value: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)

            Spacer(minLength: 8)

            Text(value)
                .font(.caption.monospacedDigit())
                .multilineTextAlignment(.trailing)
                .lineLimit(3)
        }
    }

    private func binding<Value>(for keyPath: WritableKeyPath<AppSettings, Value>) -> Binding<Value> {
        Binding(
            get: {
                appState.settings[keyPath: keyPath]
            },
            set: { newValue in
                var updatedSettings = appState.settings
                updatedSettings[keyPath: keyPath] = newValue
                deferAppStateMutation {
                    appState.updateSettings(updatedSettings)
                }
            }
        )
    }

    private var automaticallyChecksForUpdatesBinding: Binding<Bool> {
        Binding(
            get: {
                appState.automaticallyChecksForUpdates
            },
            set: { enabled in
                deferAppStateMutation {
                    appState.setAutomaticallyChecksForUpdates(enabled)
                }
            }
        )
    }

    private var launchAtLoginBinding: Binding<Bool> {
        Binding(
            get: {
                appState.settings.launchAtLogin
            },
            set: { enabled in
                deferAppStateMutation {
                    appState.setLaunchAtLogin(enabled)
                }
            }
        )
    }

    private func refreshWidgetDiagnostics() {
        widgetDiagnosticsMessage = nil
        widgetDiagnostics = appState.widgetDiagnosticsService.loadDiagnostics()
    }

    private func reloadWidget() {
        WidgetCenter.shared.reloadAllTimelines()
        refreshWidgetDiagnostics()
    }

    private func copyWidgetDiagnosticsToPasteboard() {
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(widgetDiagnostics.reportText, forType: .string)
    }

    private func migrateContactsToSharedStorage() {
        let didMigrate = appState.widgetDiagnosticsService.migrateContactsToSharedStorageIfNeeded()

        if didMigrate {
            WidgetCenter.shared.reloadAllTimelines()
        }

        refreshWidgetDiagnostics()
    }

    private func repairWidgetStorage() {
        do {
            let repairResult = try appState.widgetDiagnosticsService.repairSharedContacts(with: appState.contacts)
            WidgetCenter.shared.reloadAllTimelines()
            widgetDiagnostics = appState.widgetDiagnosticsService.loadDiagnostics(lastWriteResult: repairResult.fileResult)
            widgetDiagnosticsMessage = "Widget storage repaired. Contacts: \(repairResult.contactCount)."
        } catch {
            widgetDiagnostics = appState.widgetDiagnosticsService.loadDiagnostics()
            widgetDiagnosticsMessage = error.localizedDescription
        }
    }

    private func deferAppStateMutation(_ action: @escaping @MainActor () -> Void) {
        Task { @MainActor in
            await Task.yield()
            action()
        }
    }
}
