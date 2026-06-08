//
//  TZ Mate
//  Copyright (c) 2026 Anton Pavlov
//  GitHub: https://github.com/RemDee13
//  Licensed under the MIT License.
//

import Foundation
import WidgetKit

struct TZMateWidgetEntry: TimelineEntry {
    let date: Date
    let contacts: [Contact]
    let settings: AppSettings
    let allContactsCount: Int
    let favoritesCount: Int
    let entryContactsCount: Int
    let rawDataExists: Bool
    let sharedDefaultsAvailable: Bool
    let sharedFileExists: Bool
    let sharedFileReadable: Bool
    let sharedFilePOSIXPermissions: String?
    let appGroupContainerPath: String?
    let sourceDescription: String
    let fileReadMethod: String?
    let probeFileExists: Bool
    let probeFileReadable: Bool
    let probeFileContents: String?
    let fileReadErrorDescription: String?
    let decodeErrorDescription: String?
}

struct TZMateWidgetProvider: TimelineProvider {
    private let settingsStorageService = SettingsStorageService(allowsStandardFallback: false)
    private let sharedContactFileStore = SharedContactFileStore()

    func placeholder(in context: Context) -> TZMateWidgetEntry {
        TZMateWidgetEntry(
            date: Date(),
            contacts: [Contact.sample],
            settings: AppSettings.default,
            allContactsCount: 1,
            favoritesCount: 1,
            entryContactsCount: 1,
            rawDataExists: true,
            sharedDefaultsAvailable: true,
            sharedFileExists: true,
            sharedFileReadable: true,
            sharedFilePOSIXPermissions: "644",
            appGroupContainerPath: nil,
            sourceDescription: "placeholder",
            fileReadMethod: "placeholder",
            probeFileExists: true,
            probeFileReadable: true,
            probeFileContents: SharedContactFileStore.probeContents,
            fileReadErrorDescription: nil,
            decodeErrorDescription: nil
        )
    }

    func getSnapshot(in context: Context, completion: @escaping (TZMateWidgetEntry) -> Void) {
        completion(makeEntry(context: context))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<TZMateWidgetEntry>) -> Void) {
        let entry = makeEntry(context: context)
        let nextRefresh = Calendar.current.date(byAdding: .minute, value: 5, to: entry.date) ?? entry.date.addingTimeInterval(300)
        completion(Timeline(entries: [entry], policy: .after(nextRefresh)))
    }

    private func makeEntry(context: Context) -> TZMateWidgetEntry {
        let settings = settingsStorageService.loadSettings()
        let loadResult = loadContactsFromSharedStorage()
        let entryContacts = contactsForWidget(from: loadResult.contacts, family: context.family)

        logDebugSnapshot(
            loadResult: loadResult,
            entryContactCount: entryContacts.count,
            family: context.family
        )

        return TZMateWidgetEntry(
            date: Date(),
            contacts: entryContacts,
            settings: settings,
            allContactsCount: loadResult.contacts.count,
            favoritesCount: loadResult.favoriteCount,
            entryContactsCount: entryContacts.count,
            rawDataExists: loadResult.rawDataExists,
            sharedDefaultsAvailable: loadResult.sharedDefaultsAvailable,
            sharedFileExists: loadResult.fileExists,
            sharedFileReadable: loadResult.fileReadable,
            sharedFilePOSIXPermissions: loadResult.filePOSIXPermissions,
            appGroupContainerPath: loadResult.appGroupContainerPath,
            sourceDescription: loadResult.sourceDescription,
            fileReadMethod: loadResult.fileReadMethod,
            probeFileExists: loadResult.probeFileExists,
            probeFileReadable: loadResult.probeFileReadable,
            probeFileContents: loadResult.probeFileContents,
            fileReadErrorDescription: loadResult.fileReadErrorDescription,
            decodeErrorDescription: loadResult.decodeErrorDescription
        )
    }

    private func loadContactsFromSharedStorage() -> WidgetContactLoadResult {
        let appGroupContainerPath = FileManager.default.containerURL(
            forSecurityApplicationGroupIdentifier: Constants.appGroupIdentifier
        )?.path
        let fileResult = sharedContactFileStore.loadContacts()
        let backupFileResult = sharedContactFileStore.loadBackupContacts()
        let probeFileResult = sharedContactFileStore.loadProbeFile()
        let defaultsResult = loadContactsFromSharedDefaults(appGroupContainerPath: appGroupContainerPath)

        if fileResult.fileExists,
           fileResult.decodeErrorDescription == nil,
           fileResult.fileErrorDescription == nil {
            return WidgetContactLoadResult(
                appGroupContainerPath: appGroupContainerPath,
                fileExists: fileResult.fileExists,
                fileReadable: fileResult.fileReadable,
                filePOSIXPermissions: fileResult.posixPermissions,
                fileByteCount: fileResult.byteCount,
                fileDecodedCount: fileResult.decodedContactCount,
                fileReadMethod: fileResult.readMethod,
                sharedDefaultsAvailable: defaultsResult.sharedDefaultsAvailable,
                rawDataByteCount: defaultsResult.rawDataByteCount,
                userDefaultsDecodedCount: defaultsResult.userDefaultsDecodedCount,
                contacts: sortedContacts(fileResult.contacts),
                sourceDescription: "file",
                probeFileExists: probeFileResult.fileExists,
                probeFileReadable: probeFileResult.fileReadable,
                probeFileContents: probeFileResult.contents,
                fileReadErrorDescription: nil,
                decodeErrorDescription: nil
            )
        }

        if backupFileResult.fileExists,
           backupFileResult.decodeErrorDescription == nil,
           backupFileResult.fileErrorDescription == nil {
            return WidgetContactLoadResult(
                appGroupContainerPath: appGroupContainerPath,
                fileExists: backupFileResult.fileExists,
                fileReadable: backupFileResult.fileReadable,
                filePOSIXPermissions: backupFileResult.posixPermissions,
                fileByteCount: backupFileResult.byteCount,
                fileDecodedCount: backupFileResult.decodedContactCount,
                fileReadMethod: backupFileResult.readMethod,
                sharedDefaultsAvailable: defaultsResult.sharedDefaultsAvailable,
                rawDataByteCount: defaultsResult.rawDataByteCount,
                userDefaultsDecodedCount: defaultsResult.userDefaultsDecodedCount,
                contacts: sortedContacts(backupFileResult.contacts),
                sourceDescription: "backup-file",
                probeFileExists: probeFileResult.fileExists,
                probeFileReadable: probeFileResult.fileReadable,
                probeFileContents: probeFileResult.contents,
                fileReadErrorDescription: nil,
                decodeErrorDescription: nil
            )
        }

        let fileReadErrorDescription = fileResult.fileErrorDescription
            ?? backupFileResult.fileErrorDescription
        let decodeErrorDescription = defaultsResult.decodeErrorDescription
            ?? fileResult.decodeErrorDescription
            ?? backupFileResult.decodeErrorDescription

        return WidgetContactLoadResult(
            appGroupContainerPath: appGroupContainerPath,
            fileExists: fileResult.fileExists,
            fileReadable: fileResult.fileReadable,
            filePOSIXPermissions: fileResult.posixPermissions,
            fileByteCount: fileResult.byteCount,
            fileDecodedCount: fileResult.decodedContactCount,
            fileReadMethod: fileResult.readMethod,
            sharedDefaultsAvailable: defaultsResult.sharedDefaultsAvailable,
            rawDataByteCount: defaultsResult.rawDataByteCount,
            userDefaultsDecodedCount: defaultsResult.userDefaultsDecodedCount,
            contacts: defaultsResult.contacts,
            sourceDescription: defaultsResult.contacts.isEmpty ? "empty" : "user-defaults",
            probeFileExists: probeFileResult.fileExists,
            probeFileReadable: probeFileResult.fileReadable,
            probeFileContents: probeFileResult.contents,
            fileReadErrorDescription: defaultsResult.contacts.isEmpty ? fileReadErrorDescription : nil,
            decodeErrorDescription: decodeErrorDescription
        )
    }

    private func loadContactsFromSharedDefaults(appGroupContainerPath: String?) -> WidgetContactLoadResult {
        guard let sharedDefaults = UserDefaults(suiteName: Constants.appGroupIdentifier) else {
            return WidgetContactLoadResult(
                appGroupContainerPath: appGroupContainerPath,
                fileExists: false,
                fileReadable: false,
                filePOSIXPermissions: nil,
                fileByteCount: 0,
                fileDecodedCount: 0,
                fileReadMethod: nil,
                sharedDefaultsAvailable: false,
                rawDataByteCount: nil,
                userDefaultsDecodedCount: 0,
                contacts: [],
                sourceDescription: "empty",
                probeFileExists: false,
                probeFileReadable: false,
                probeFileContents: nil,
                fileReadErrorDescription: nil,
                decodeErrorDescription: nil
            )
        }

        guard let rawData = sharedDefaults.data(forKey: Constants.contactsStorageKey) else {
            return WidgetContactLoadResult(
                appGroupContainerPath: appGroupContainerPath,
                fileExists: false,
                fileReadable: false,
                filePOSIXPermissions: nil,
                fileByteCount: 0,
                fileDecodedCount: 0,
                fileReadMethod: nil,
                sharedDefaultsAvailable: true,
                rawDataByteCount: nil,
                userDefaultsDecodedCount: 0,
                contacts: [],
                sourceDescription: "empty",
                probeFileExists: false,
                probeFileReadable: false,
                probeFileContents: nil,
                fileReadErrorDescription: nil,
                decodeErrorDescription: nil
            )
        }

        do {
            let contacts = try JSONDecoder().decode([Contact].self, from: rawData)
            return WidgetContactLoadResult(
                appGroupContainerPath: appGroupContainerPath,
                fileExists: false,
                fileReadable: false,
                filePOSIXPermissions: nil,
                fileByteCount: 0,
                fileDecodedCount: 0,
                fileReadMethod: nil,
                sharedDefaultsAvailable: true,
                rawDataByteCount: rawData.count,
                userDefaultsDecodedCount: contacts.count,
                contacts: sortedContacts(contacts),
                sourceDescription: "user-defaults",
                probeFileExists: false,
                probeFileReadable: false,
                probeFileContents: nil,
                fileReadErrorDescription: nil,
                decodeErrorDescription: nil
            )
        } catch {
            return WidgetContactLoadResult(
                appGroupContainerPath: appGroupContainerPath,
                fileExists: false,
                fileReadable: false,
                filePOSIXPermissions: nil,
                fileByteCount: 0,
                fileDecodedCount: 0,
                fileReadMethod: nil,
                sharedDefaultsAvailable: true,
                rawDataByteCount: rawData.count,
                userDefaultsDecodedCount: 0,
                contacts: [],
                sourceDescription: "empty",
                probeFileExists: false,
                probeFileReadable: false,
                probeFileContents: nil,
                fileReadErrorDescription: nil,
                decodeErrorDescription: String(describing: error)
            )
        }
    }

    private func contactsForWidget(from contacts: [Contact], family: WidgetFamily) -> [Contact] {
        let sortedContacts = sortedContacts(contacts)
        let favoriteContacts = sortedContacts.filter(\.isFavorite)
        let displayContacts = favoriteContacts.isEmpty ? sortedContacts : favoriteContacts
        let limit = contactLimit(for: family)

        return Array(displayContacts.prefix(limit))
    }

    private func sortedContacts(_ contacts: [Contact]) -> [Contact] {
        contacts.sorted { leftContact, rightContact in
            if leftContact.isFavorite != rightContact.isFavorite {
                return leftContact.isFavorite && !rightContact.isFavorite
            }

            switch (leftContact.widgetOrder, rightContact.widgetOrder) {
            case let (leftOrder?, rightOrder?) where leftOrder != rightOrder:
                return leftOrder < rightOrder
            case (_?, nil):
                return true
            case (nil, _?):
                return false
            default:
                break
            }

            let nameComparison = leftContact.name.localizedStandardCompare(rightContact.name)
            if nameComparison != .orderedSame {
                return nameComparison == .orderedAscending
            }

            return leftContact.createdAt < rightContact.createdAt
        }
    }

    private func contactLimit(for family: WidgetFamily) -> Int {
        switch family {
        case .systemSmall:
            return 2
        case .systemMedium:
            return 4
        case .systemLarge:
            return 8
        default:
            return 4
        }
    }

    private func logDebugSnapshot(
        loadResult: WidgetContactLoadResult,
        entryContactCount: Int,
        family: WidgetFamily
    ) {
        #if DEBUG
        WidgetDebugDiagnostics.log(
            loadResult: loadResult,
            entryContactCount: entryContactCount,
            family: family
        )
        #endif
    }
}

private struct WidgetContactLoadResult {
    let appGroupContainerPath: String?
    let fileExists: Bool
    let fileReadable: Bool
    let filePOSIXPermissions: String?
    let fileByteCount: Int
    let fileDecodedCount: Int
    let fileReadMethod: String?
    let sharedDefaultsAvailable: Bool
    let rawDataByteCount: Int?
    let userDefaultsDecodedCount: Int
    let contacts: [Contact]
    let sourceDescription: String
    let probeFileExists: Bool
    let probeFileReadable: Bool
    let probeFileContents: String?
    let fileReadErrorDescription: String?
    let decodeErrorDescription: String?

    var rawDataExists: Bool {
        rawDataByteCount != nil
    }

    var favoriteCount: Int {
        contacts.filter(\.isFavorite).count
    }
}

#if DEBUG
private enum WidgetDebugDiagnostics {
    static func log(loadResult: WidgetContactLoadResult, entryContactCount: Int, family: WidgetFamily) {
        print(
            "TZ Mate widget provider: appGroup=\(Constants.appGroupIdentifier) containerURL=\(loadResult.appGroupContainerPath ?? "nil") source=\(loadResult.sourceDescription) probeExists=\(loadResult.probeFileExists) probeReadable=\(loadResult.probeFileReadable) probeContents=\(loadResult.probeFileContents ?? "nil") fileExists=\(loadResult.fileExists) fileReadable=\(loadResult.fileReadable) fileReadMethod=\(loadResult.fileReadMethod ?? "nil") filePermissions=\(loadResult.filePOSIXPermissions ?? "nil") fileBytes=\(loadResult.fileByteCount) fileDecoded=\(loadResult.fileDecodedCount) userDefaultsRaw=\(loadResult.rawDataExists) userDefaultsBytes=\(loadResult.rawDataByteCount ?? 0) userDefaultsDecoded=\(loadResult.userDefaultsDecodedCount) sharedDefaultsAvailable=\(loadResult.sharedDefaultsAvailable) decoded=\(loadResult.contacts.count) favorites=\(loadResult.favoriteCount) entryContacts=\(entryContactCount) family=\(family)"
        )

        if let fileReadErrorDescription = loadResult.fileReadErrorDescription {
            print(
                "TZ Mate widget provider file read error: \(fileReadErrorDescription)"
            )
        }

        if let decodeErrorDescription = loadResult.decodeErrorDescription {
            print(
                "TZ Mate widget provider decode error: \(decodeErrorDescription)"
            )
        }
    }
}
#endif
