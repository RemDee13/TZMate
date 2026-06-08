//
//  TZ Mate
//  Copyright (c) 2026 Anton Pavlov
//  GitHub: https://github.com/RemDee13
//  Licensed under the MIT License.
//

import Darwin
import Foundation

struct SharedContactFileResult: Equatable {
    let containerAvailable: Bool
    let fileExists: Bool
    let filePath: String?
    let fileReadable: Bool
    let posixPermissions: String?
    let ownerAccountName: String?
    let groupOwnerAccountName: String?
    let byteCount: Int
    let contacts: [Contact]
    let readMethod: String?
    let directReadErrorDescription: String?
    let coordinatedReadErrorDescription: String?
    let decodeErrorDescription: String?
    let fileErrorDescription: String?
    let attemptedWritePath: String?
    let atomicWriteErrorDescription: String?
    let fallbackWriteErrorDescription: String?

    init(
        containerAvailable: Bool,
        fileExists: Bool,
        filePath: String?,
        fileReadable: Bool,
        posixPermissions: String?,
        ownerAccountName: String? = nil,
        groupOwnerAccountName: String? = nil,
        byteCount: Int,
        contacts: [Contact],
        readMethod: String? = nil,
        directReadErrorDescription: String? = nil,
        coordinatedReadErrorDescription: String? = nil,
        decodeErrorDescription: String?,
        fileErrorDescription: String?,
        attemptedWritePath: String? = nil,
        atomicWriteErrorDescription: String? = nil,
        fallbackWriteErrorDescription: String? = nil
    ) {
        self.containerAvailable = containerAvailable
        self.fileExists = fileExists
        self.filePath = filePath
        self.fileReadable = fileReadable
        self.posixPermissions = posixPermissions
        self.ownerAccountName = ownerAccountName
        self.groupOwnerAccountName = groupOwnerAccountName
        self.byteCount = byteCount
        self.contacts = contacts
        self.readMethod = readMethod
        self.directReadErrorDescription = directReadErrorDescription
        self.coordinatedReadErrorDescription = coordinatedReadErrorDescription
        self.decodeErrorDescription = decodeErrorDescription
        self.fileErrorDescription = fileErrorDescription
        self.attemptedWritePath = attemptedWritePath
        self.atomicWriteErrorDescription = atomicWriteErrorDescription
        self.fallbackWriteErrorDescription = fallbackWriteErrorDescription
    }

    var decodedContactCount: Int {
        contacts.count
    }

    var decodedFavoriteCount: Int {
        contacts.filter(\.isFavorite).count
    }
}

struct SharedProbeFileResult: Equatable {
    let containerAvailable: Bool
    let fileExists: Bool
    let filePath: String?
    let fileReadable: Bool
    let posixPermissions: String?
    let byteCount: Int
    let contents: String?
    let readMethod: String?
    let fileErrorDescription: String?
}

struct SharedContactFileStore {
    static let fileName = "contacts.json"
    static let backupFileName = "contacts-backup.json"
    static let probeFileName = "widget-probe.txt"
    static let probeContents = "TZ Mate probe OK"

    private let fileManager: FileManager

    init(fileManager: FileManager = .default) {
        self.fileManager = fileManager
    }

    func saveContacts(_ contacts: [Contact]) throws -> SharedContactFileResult {
        guard let containerURL, let fileURL else {
            throw SharedContactFileStoreError.containerUnavailable
        }

        let data = try JSONEncoder().encode(contacts)
        try validateContainerDirectory(at: containerURL)

        let writeDiagnostics = try write(data, to: fileURL)
        try setReadablePermissions(at: fileURL)
        clearRestrictiveExtendedAttributes(at: fileURL)
        saveBackupContacts(data)
        _ = try? saveProbeFile()

        #if DEBUG
        print("TZ Mate app shared file: saved contacts=\(contacts.count) path=\(fileURL.path)")
        #endif

        let result = loadContacts()
        return result.withWriteDiagnostics(
            attemptedWritePath: fileURL.path,
            atomicWriteErrorDescription: writeDiagnostics.atomicWriteErrorDescription,
            fallbackWriteErrorDescription: writeDiagnostics.fallbackWriteErrorDescription
        )
    }

    func loadContacts() -> SharedContactFileResult {
        loadContacts(from: fileURL)
    }

    func loadBackupContacts() -> SharedContactFileResult {
        loadContacts(from: backupFileURL)
    }

    @discardableResult
    func saveProbeFile() throws -> SharedProbeFileResult {
        guard let containerURL, let probeFileURL else {
            throw SharedContactFileStoreError.containerUnavailable
        }

        try validateContainerDirectory(at: containerURL)
        let data = Data(Self.probeContents.utf8)
        _ = try write(data, to: probeFileURL)
        try setReadablePermissions(at: probeFileURL)
        clearRestrictiveExtendedAttributes(at: probeFileURL)

        return loadProbeFile()
    }

    func loadProbeFile() -> SharedProbeFileResult {
        guard let probeFileURL else {
            return SharedProbeFileResult(
                containerAvailable: false,
                fileExists: false,
                filePath: nil,
                fileReadable: false,
                posixPermissions: nil,
                byteCount: 0,
                contents: nil,
                readMethod: nil,
                fileErrorDescription: nil
            )
        }

        guard fileManager.fileExists(atPath: probeFileURL.path) else {
            return SharedProbeFileResult(
                containerAvailable: true,
                fileExists: false,
                filePath: probeFileURL.path,
                fileReadable: false,
                posixPermissions: nil,
                byteCount: 0,
                contents: nil,
                readMethod: nil,
                fileErrorDescription: nil
            )
        }

        let metadata = fileMetadata(at: probeFileURL)
        let readResult = readData(from: probeFileURL)

        switch readResult {
        case let .success(data, method):
            return SharedProbeFileResult(
                containerAvailable: true,
                fileExists: true,
                filePath: probeFileURL.path,
                fileReadable: metadata.isReadable,
                posixPermissions: metadata.posixPermissions,
                byteCount: data.count,
                contents: String(data: data, encoding: .utf8),
                readMethod: method,
                fileErrorDescription: nil
            )
        case let .failure(directError, coordinatedError):
            let fileError = "Direct read failed: \(directError). Coordinated read failed: \(coordinatedError)."
            return SharedProbeFileResult(
                containerAvailable: true,
                fileExists: true,
                filePath: probeFileURL.path,
                fileReadable: metadata.isReadable,
                posixPermissions: metadata.posixPermissions,
                byteCount: byteCount(at: probeFileURL),
                contents: nil,
                readMethod: nil,
                fileErrorDescription: fileError
            )
        }
    }

    var fileURL: URL? {
        containerURL?.appendingPathComponent(Self.fileName, isDirectory: false)
    }

    var backupFileURL: URL? {
        containerURL?.appendingPathComponent(Self.backupFileName, isDirectory: false)
    }

    var probeFileURL: URL? {
        containerURL?.appendingPathComponent(Self.probeFileName, isDirectory: false)
    }

    private var containerURL: URL? {
        fileManager
            .containerURL(forSecurityApplicationGroupIdentifier: Constants.appGroupIdentifier)
    }

    private func loadContacts(from fileURL: URL?) -> SharedContactFileResult {
        guard let fileURL else {
            return SharedContactFileResult(
                containerAvailable: false,
                fileExists: false,
                filePath: nil,
                fileReadable: false,
                posixPermissions: nil,
                byteCount: 0,
                contacts: [],
                decodeErrorDescription: nil,
                fileErrorDescription: nil
            )
        }

        guard fileManager.fileExists(atPath: fileURL.path) else {
            return SharedContactFileResult(
                containerAvailable: true,
                fileExists: false,
                filePath: fileURL.path,
                fileReadable: false,
                posixPermissions: nil,
                byteCount: 0,
                contacts: [],
                decodeErrorDescription: nil,
                fileErrorDescription: nil
            )
        }

        let metadata = fileMetadata(at: fileURL)
        let readResult = readData(from: fileURL)

        switch readResult {
        case let .success(data, method):
            do {
                let contacts = try JSONDecoder().decode([Contact].self, from: data)
                return SharedContactFileResult(
                    containerAvailable: true,
                    fileExists: true,
                    filePath: fileURL.path,
                    fileReadable: metadata.isReadable,
                    posixPermissions: metadata.posixPermissions,
                    ownerAccountName: metadata.ownerAccountName,
                    groupOwnerAccountName: metadata.groupOwnerAccountName,
                    byteCount: data.count,
                    contacts: contacts,
                    readMethod: method,
                    decodeErrorDescription: nil,
                    fileErrorDescription: nil
                )
            } catch {
                return SharedContactFileResult(
                    containerAvailable: true,
                    fileExists: true,
                    filePath: fileURL.path,
                    fileReadable: metadata.isReadable,
                    posixPermissions: metadata.posixPermissions,
                    ownerAccountName: metadata.ownerAccountName,
                    groupOwnerAccountName: metadata.groupOwnerAccountName,
                    byteCount: data.count,
                    contacts: [],
                    readMethod: method,
                    decodeErrorDescription: String(describing: error),
                    fileErrorDescription: nil
                )
            }
        case let .failure(directError, coordinatedError):
            let fileError = "Direct read failed: \(directError). Coordinated read failed: \(coordinatedError)."
            return SharedContactFileResult(
                containerAvailable: true,
                fileExists: true,
                filePath: fileURL.path,
                fileReadable: metadata.isReadable,
                posixPermissions: metadata.posixPermissions,
                ownerAccountName: metadata.ownerAccountName,
                groupOwnerAccountName: metadata.groupOwnerAccountName,
                byteCount: byteCount(at: fileURL),
                contacts: [],
                directReadErrorDescription: directError,
                coordinatedReadErrorDescription: coordinatedError,
                decodeErrorDescription: nil,
                fileErrorDescription: fileError
            )
        }
    }

    private func readData(from fileURL: URL) -> SharedFileReadResult {
        do {
            return .success(try Data(contentsOf: fileURL), method: "direct")
        } catch {
            let directErrorDescription = error.localizedDescription

            do {
                let data = try coordinatedReadData(from: fileURL)
                return .success(data, method: "coordinated")
            } catch {
                return .failure(
                    directErrorDescription: directErrorDescription,
                    coordinatedErrorDescription: error.localizedDescription
                )
            }
        }
    }

    private func coordinatedReadData(from fileURL: URL) throws -> Data {
        var coordinatorError: NSError?
        var accessorResult: Result<Data, Error>?

        NSFileCoordinator(filePresenter: nil).coordinate(
            readingItemAt: fileURL,
            options: [],
            error: &coordinatorError
        ) { readableURL in
            accessorResult = Result {
                try Data(contentsOf: readableURL)
            }
        }

        if let accessorResult {
            return try accessorResult.get()
        }

        if let coordinatorError {
            throw coordinatorError
        }

        throw SharedContactFileStoreError.coordinatedReadFailed(filePath: fileURL.path)
    }

    private func byteCount(at fileURL: URL) -> Int {
        do {
            let attributes = try fileManager.attributesOfItem(atPath: fileURL.path)
            return attributes[.size] as? Int ?? 0
        } catch {
            return 0
        }
    }

    private func write(_ data: Data, to fileURL: URL) throws -> SharedContactWriteDiagnostics {
        do {
            try data.write(to: fileURL, options: [.atomic])
            return SharedContactWriteDiagnostics(
                atomicWriteErrorDescription: nil,
                fallbackWriteErrorDescription: nil
            )
        } catch {
            let atomicErrorDescription = error.localizedDescription

            do {
                try data.write(to: fileURL, options: [])
                return SharedContactWriteDiagnostics(
                    atomicWriteErrorDescription: atomicErrorDescription,
                    fallbackWriteErrorDescription: nil
                )
            } catch {
                throw SharedContactFileStoreError.writeFailed(
                    filePath: fileURL.path,
                    atomicErrorDescription: atomicErrorDescription,
                    fallbackErrorDescription: error.localizedDescription
                )
            }
        }
    }

    private func saveBackupContacts(_ data: Data) {
        guard let backupFileURL else {
            return
        }

        do {
            _ = try write(data, to: backupFileURL)
            try setReadablePermissions(at: backupFileURL)
            clearRestrictiveExtendedAttributes(at: backupFileURL)
        } catch {
            #if DEBUG
            print("TZ Mate app shared file: failed to save backup contacts file: \(error.localizedDescription)")
            #endif
        }
    }

    private func validateContainerDirectory(at directoryURL: URL) throws {
        var isDirectory: ObjCBool = false
        guard fileManager.fileExists(atPath: directoryURL.path, isDirectory: &isDirectory),
              isDirectory.boolValue else {
            throw SharedContactFileStoreError.containerUnavailable
        }
    }

    private func setReadablePermissions(at fileURL: URL) throws {
        try fileManager.setAttributes(
            [.posixPermissions: 0o644],
            ofItemAtPath: fileURL.path
        )
    }

    private func clearRestrictiveExtendedAttributes(at fileURL: URL) {
        fileURL.path.withCString { path in
            _ = removexattr(path, "com.apple.quarantine", 0)
        }
    }

    private func fileMetadata(at fileURL: URL) -> (
        isReadable: Bool,
        posixPermissions: String?,
        ownerAccountName: String?,
        groupOwnerAccountName: String?
    ) {
        let permissions: String?
        let ownerAccountName: String?
        let groupOwnerAccountName: String?

        do {
            let attributes = try fileManager.attributesOfItem(atPath: fileURL.path)
            if let value = attributes[.posixPermissions] as? NSNumber {
                permissions = String(format: "%o", value.intValue)
            } else if let value = attributes[.posixPermissions] as? Int {
                permissions = String(format: "%o", value)
            } else {
                permissions = nil
            }

            ownerAccountName = attributes[.ownerAccountName] as? String
            groupOwnerAccountName = attributes[.groupOwnerAccountName] as? String
        } catch {
            permissions = nil
            ownerAccountName = nil
            groupOwnerAccountName = nil
        }

        return (
            fileManager.isReadableFile(atPath: fileURL.path),
            permissions,
            ownerAccountName,
            groupOwnerAccountName
        )
    }
}

enum SharedContactFileStoreError: LocalizedError {
    case containerUnavailable
    case coordinatedReadFailed(filePath: String)
    case writeFailed(filePath: String, atomicErrorDescription: String, fallbackErrorDescription: String)

    var errorDescription: String? {
        switch self {
        case .containerUnavailable:
            return "App Group storage is not available. Check Signing & Capabilities."
        case let .coordinatedReadFailed(filePath):
            return "Could not coordinate reading \(filePath)."
        case let .writeFailed(filePath, atomicErrorDescription, fallbackErrorDescription):
            return "Could not write contacts to \(filePath). Atomic write failed: \(atomicErrorDescription). Direct write failed: \(fallbackErrorDescription)."
        }
    }
}

private enum SharedFileReadResult {
    case success(Data, method: String)
    case failure(directErrorDescription: String, coordinatedErrorDescription: String)
}

private struct SharedContactWriteDiagnostics {
    let atomicWriteErrorDescription: String?
    let fallbackWriteErrorDescription: String?
}

private extension SharedContactFileResult {
    func withWriteDiagnostics(
        attemptedWritePath: String?,
        atomicWriteErrorDescription: String?,
        fallbackWriteErrorDescription: String?
    ) -> SharedContactFileResult {
        SharedContactFileResult(
            containerAvailable: containerAvailable,
            fileExists: fileExists,
            filePath: filePath,
            fileReadable: fileReadable,
            posixPermissions: posixPermissions,
            ownerAccountName: ownerAccountName,
            groupOwnerAccountName: groupOwnerAccountName,
            byteCount: byteCount,
            contacts: contacts,
            readMethod: readMethod,
            directReadErrorDescription: directReadErrorDescription,
            coordinatedReadErrorDescription: coordinatedReadErrorDescription,
            decodeErrorDescription: decodeErrorDescription,
            fileErrorDescription: fileErrorDescription,
            attemptedWritePath: attemptedWritePath,
            atomicWriteErrorDescription: atomicWriteErrorDescription,
            fallbackWriteErrorDescription: fallbackWriteErrorDescription
        )
    }
}
