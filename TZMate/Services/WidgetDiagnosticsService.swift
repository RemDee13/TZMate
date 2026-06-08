//
//  TZ Mate
//  Copyright (c) 2026 Anton Pavlov
//  GitHub: https://github.com/RemDee13
//  Licensed under the MIT License.
//

import Foundation

struct WidgetDiagnostics: Equatable {
    let sharedDefaultsAvailable: Bool
    let appGroupContainerAvailable: Bool
    let appGroupContainerPath: String?
    let sharedFileExists: Bool
    let sharedFilePath: String?
    let sharedFileReadable: Bool
    let sharedFilePOSIXPermissions: String?
    let sharedFileOwner: String?
    let sharedFileGroup: String?
    let sharedFileByteCount: Int
    let sharedFileContactsCount: Int
    let sharedFileFavoritesCount: Int
    let sharedFileReadMethod: String?
    let sharedFileDirectReadErrorDescription: String?
    let sharedFileCoordinatedReadErrorDescription: String?
    let sharedFileDecodeErrorDescription: String?
    let sharedFileErrorDescription: String?
    let sharedFileAttemptedWritePath: String?
    let sharedFileAtomicWriteErrorDescription: String?
    let sharedFileFallbackWriteErrorDescription: String?
    let backupFileExists: Bool
    let backupFilePath: String?
    let backupFileReadable: Bool
    let backupFilePOSIXPermissions: String?
    let backupFileByteCount: Int
    let backupFileContactsCount: Int
    let backupFileReadMethod: String?
    let backupFileDirectReadErrorDescription: String?
    let backupFileCoordinatedReadErrorDescription: String?
    let probeFileExists: Bool
    let probeFilePath: String?
    let probeFileReadable: Bool
    let probeFilePOSIXPermissions: String?
    let probeFileByteCount: Int
    let probeFileContents: String?
    let probeFileReadMethod: String?
    let probeFileErrorDescription: String?
    let sharedContactsRawDataExists: Bool
    let sharedContactsCount: Int
    let sharedFavoritesCount: Int
    let standardContactsRawDataExists: Bool
    let standardContactsCount: Int
    let migrationNeeded: Bool
    let appGroupIdentifier: String
    let contactsStorageKey: String

    static let empty = WidgetDiagnostics(
        sharedDefaultsAvailable: false,
        appGroupContainerAvailable: false,
        appGroupContainerPath: nil,
        sharedFileExists: false,
        sharedFilePath: nil,
        sharedFileReadable: false,
        sharedFilePOSIXPermissions: nil,
        sharedFileOwner: nil,
        sharedFileGroup: nil,
        sharedFileByteCount: 0,
        sharedFileContactsCount: 0,
        sharedFileFavoritesCount: 0,
        sharedFileReadMethod: nil,
        sharedFileDirectReadErrorDescription: nil,
        sharedFileCoordinatedReadErrorDescription: nil,
        sharedFileDecodeErrorDescription: nil,
        sharedFileErrorDescription: nil,
        sharedFileAttemptedWritePath: nil,
        sharedFileAtomicWriteErrorDescription: nil,
        sharedFileFallbackWriteErrorDescription: nil,
        backupFileExists: false,
        backupFilePath: nil,
        backupFileReadable: false,
        backupFilePOSIXPermissions: nil,
        backupFileByteCount: 0,
        backupFileContactsCount: 0,
        backupFileReadMethod: nil,
        backupFileDirectReadErrorDescription: nil,
        backupFileCoordinatedReadErrorDescription: nil,
        probeFileExists: false,
        probeFilePath: nil,
        probeFileReadable: false,
        probeFilePOSIXPermissions: nil,
        probeFileByteCount: 0,
        probeFileContents: nil,
        probeFileReadMethod: nil,
        probeFileErrorDescription: nil,
        sharedContactsRawDataExists: false,
        sharedContactsCount: 0,
        sharedFavoritesCount: 0,
        standardContactsRawDataExists: false,
        standardContactsCount: 0,
        migrationNeeded: false,
        appGroupIdentifier: Constants.appGroupIdentifier,
        contactsStorageKey: Constants.contactsStorageKey
    )

    var reportText: String {
        [
            "TZ Mate Widget Diagnostics",
            "App Group: \(appGroupIdentifier)",
            "Storage key: \(contactsStorageKey)",
            "Shared storage: \(sharedDefaultsAvailable ? "Available" : "Not available")",
            "App Group container: \(appGroupContainerAvailable ? "Available" : "Not available")",
            "App Group container path: \(appGroupContainerPath ?? "nil")",
            "Shared file exists: \(sharedFileExists ? "Yes" : "No")",
            "Shared file path: \(sharedFilePath ?? "nil")",
            "Shared file readable: \(sharedFileReadable ? "Yes" : "No")",
            "Shared file permissions: \(sharedFilePOSIXPermissions ?? "nil")",
            "Shared file owner: \(sharedFileOwner ?? "nil")",
            "Shared file group: \(sharedFileGroup ?? "nil")",
            "Shared file bytes: \(sharedFileByteCount)",
            "Shared file contacts: \(sharedFileContactsCount)",
            "Shared file favorites: \(sharedFileFavoritesCount)",
            "Shared file read method: \(sharedFileReadMethod ?? "None")",
            "Shared file direct read error: \(sharedFileDirectReadErrorDescription ?? "None")",
            "Shared file coordinated read error: \(sharedFileCoordinatedReadErrorDescription ?? "None")",
            "Shared file decode error: \(sharedFileDecodeErrorDescription ?? "None")",
            "Shared file error: \(sharedFileErrorDescription ?? "None")",
            "Last write path: \(sharedFileAttemptedWritePath ?? "None")",
            "Atomic write error: \(sharedFileAtomicWriteErrorDescription ?? "None")",
            "Fallback write error: \(sharedFileFallbackWriteErrorDescription ?? "None")",
            "Backup file exists: \(backupFileExists ? "Yes" : "No")",
            "Backup file path: \(backupFilePath ?? "nil")",
            "Backup file readable: \(backupFileReadable ? "Yes" : "No")",
            "Backup file permissions: \(backupFilePOSIXPermissions ?? "nil")",
            "Backup file bytes: \(backupFileByteCount)",
            "Backup file contacts: \(backupFileContactsCount)",
            "Backup file read method: \(backupFileReadMethod ?? "None")",
            "Backup file direct read error: \(backupFileDirectReadErrorDescription ?? "None")",
            "Backup file coordinated read error: \(backupFileCoordinatedReadErrorDescription ?? "None")",
            "Probe file exists: \(probeFileExists ? "Yes" : "No")",
            "Probe file path: \(probeFilePath ?? "nil")",
            "Probe file readable: \(probeFileReadable ? "Yes" : "No")",
            "Probe file permissions: \(probeFilePOSIXPermissions ?? "nil")",
            "Probe file bytes: \(probeFileByteCount)",
            "Probe file contents: \(probeFileContents ?? "nil")",
            "Probe file read method: \(probeFileReadMethod ?? "None")",
            "Probe file error: \(probeFileErrorDescription ?? "None")",
            "Shared raw data exists: \(sharedContactsRawDataExists ? "Yes" : "No")",
            "Shared contacts: \(sharedContactsCount)",
            "Shared favorites: \(sharedFavoritesCount)",
            "Standard raw data exists: \(standardContactsRawDataExists ? "Yes" : "No")",
            "Standard contacts: \(standardContactsCount)",
            "Migration needed: \(migrationNeeded ? "Yes" : "No")"
        ].joined(separator: "\n")
    }
}

struct WidgetDiagnosticsService {
    private let sharedUserDefaults: UserDefaults?
    private let standardUserDefaults: UserDefaults
    private let sharedContactFileStore: SharedContactFileStore
    private let contactsKey = Constants.contactsStorageKey

    init(
        sharedUserDefaults: UserDefaults? = UserDefaults(suiteName: Constants.appGroupIdentifier),
        standardUserDefaults: UserDefaults = .standard,
        sharedContactFileStore: SharedContactFileStore = SharedContactFileStore()
    ) {
        self.sharedUserDefaults = sharedUserDefaults
        self.standardUserDefaults = standardUserDefaults
        self.sharedContactFileStore = sharedContactFileStore
    }

    func loadDiagnostics(lastWriteResult: SharedContactFileResult? = nil) -> WidgetDiagnostics {
        let sharedData = sharedUserDefaults?.data(forKey: contactsKey)
        let standardData = standardUserDefaults.data(forKey: contactsKey)
        let sharedContacts = sharedData.flatMap { Self.decodeContacts(from: $0) } ?? []
        let standardContacts = standardData.flatMap { Self.decodeContacts(from: $0) } ?? []
        let appGroupContainerURL = Self.appGroupContainerURL()
        let sharedFileResult = lastWriteResult ?? sharedContactFileStore.loadContacts()
        let backupFileResult = sharedContactFileStore.loadBackupContacts()
        let probeFileResult = sharedContactFileStore.loadProbeFile()

        return WidgetDiagnostics(
            sharedDefaultsAvailable: sharedUserDefaults != nil,
            appGroupContainerAvailable: appGroupContainerURL != nil,
            appGroupContainerPath: appGroupContainerURL?.path,
            sharedFileExists: sharedFileResult.fileExists,
            sharedFilePath: sharedFileResult.filePath,
            sharedFileReadable: sharedFileResult.fileReadable,
            sharedFilePOSIXPermissions: sharedFileResult.posixPermissions,
            sharedFileOwner: sharedFileResult.ownerAccountName,
            sharedFileGroup: sharedFileResult.groupOwnerAccountName,
            sharedFileByteCount: sharedFileResult.byteCount,
            sharedFileContactsCount: sharedFileResult.decodedContactCount,
            sharedFileFavoritesCount: sharedFileResult.decodedFavoriteCount,
            sharedFileReadMethod: sharedFileResult.readMethod,
            sharedFileDirectReadErrorDescription: sharedFileResult.directReadErrorDescription,
            sharedFileCoordinatedReadErrorDescription: sharedFileResult.coordinatedReadErrorDescription,
            sharedFileDecodeErrorDescription: sharedFileResult.decodeErrorDescription,
            sharedFileErrorDescription: sharedFileResult.fileErrorDescription,
            sharedFileAttemptedWritePath: sharedFileResult.attemptedWritePath,
            sharedFileAtomicWriteErrorDescription: sharedFileResult.atomicWriteErrorDescription,
            sharedFileFallbackWriteErrorDescription: sharedFileResult.fallbackWriteErrorDescription,
            backupFileExists: backupFileResult.fileExists,
            backupFilePath: backupFileResult.filePath,
            backupFileReadable: backupFileResult.fileReadable,
            backupFilePOSIXPermissions: backupFileResult.posixPermissions,
            backupFileByteCount: backupFileResult.byteCount,
            backupFileContactsCount: backupFileResult.decodedContactCount,
            backupFileReadMethod: backupFileResult.readMethod,
            backupFileDirectReadErrorDescription: backupFileResult.directReadErrorDescription,
            backupFileCoordinatedReadErrorDescription: backupFileResult.coordinatedReadErrorDescription,
            probeFileExists: probeFileResult.fileExists,
            probeFilePath: probeFileResult.filePath,
            probeFileReadable: probeFileResult.fileReadable,
            probeFilePOSIXPermissions: probeFileResult.posixPermissions,
            probeFileByteCount: probeFileResult.byteCount,
            probeFileContents: probeFileResult.contents,
            probeFileReadMethod: probeFileResult.readMethod,
            probeFileErrorDescription: probeFileResult.fileErrorDescription,
            sharedContactsRawDataExists: sharedData != nil,
            sharedContactsCount: sharedContacts.count,
            sharedFavoritesCount: sharedContacts.filter(\.isFavorite).count,
            standardContactsRawDataExists: standardData != nil,
            standardContactsCount: standardContacts.count,
            migrationNeeded: sharedContacts.isEmpty && !standardContacts.isEmpty,
            appGroupIdentifier: Constants.appGroupIdentifier,
            contactsStorageKey: contactsKey
        )
    }

    @discardableResult
    func migrateContactsToSharedStorageIfNeeded() -> Bool {
        guard let sharedUserDefaults,
              let standardData = standardUserDefaults.data(forKey: contactsKey),
              let standardContacts = Self.decodeContacts(from: standardData),
              !standardContacts.isEmpty else {
            return false
        }

        let sharedData = sharedUserDefaults.data(forKey: contactsKey)
        let sharedContacts = sharedData.flatMap { Self.decodeContacts(from: $0) } ?? []

        guard sharedContacts.isEmpty else {
            return false
        }

        sharedUserDefaults.set(standardData, forKey: contactsKey)
        _ = sharedUserDefaults.synchronize()
        return true
    }

    @discardableResult
    func repairSharedContacts(with contacts: [Contact]) throws -> WidgetRepairResult {
        guard let sharedUserDefaults else {
            throw WidgetDiagnosticsError.sharedDefaultsUnavailable
        }

        let data = try JSONEncoder().encode(contacts)
        let fileResult = try sharedContactFileStore.saveContacts(contacts)
        sharedUserDefaults.set(data, forKey: contactsKey)
        _ = sharedUserDefaults.synchronize()
        return WidgetRepairResult(contactCount: contacts.count, fileResult: fileResult)
    }

    private static func decodeContacts(from data: Data) -> [Contact]? {
        do {
            return try JSONDecoder().decode([Contact].self, from: data)
        } catch {
            #if DEBUG
            print("TZ Mate diagnostics: failed to decode contacts: \(error)")
            #endif
            return nil
        }
    }

    private static func appGroupContainerURL() -> URL? {
        FileManager.default.containerURL(
            forSecurityApplicationGroupIdentifier: Constants.appGroupIdentifier
        )
    }
}

struct WidgetRepairResult {
    let contactCount: Int
    let fileResult: SharedContactFileResult
}

enum WidgetDiagnosticsError: LocalizedError {
    case sharedDefaultsUnavailable

    var errorDescription: String? {
        switch self {
        case .sharedDefaultsUnavailable:
            return "App Group storage is not available. Check Signing & Capabilities."
        }
    }
}
