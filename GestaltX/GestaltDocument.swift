// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 huamidev
import Foundation
import CoreFoundation
import CryptoKit

struct GestaltFailure: LocalizedError, Sendable {
    let key: String
    var errorDescription: String? { NSLocalizedString(key, comment: "") }
    init(_ key: String) { self.key = key }
}

enum PlistValueKind: String, CaseIterable, Identifiable, Sendable {
    case string = "String", integer = "Integer", real = "Real", boolean = "Boolean"
    case data = "Data", array = "Array", dictionary = "Dictionary", date = "Date"
    var id: String { rawValue }

    static func detect(_ value: Any) -> Self {
        if let number = value as? NSNumber {
            if CFGetTypeID(number) == CFBooleanGetTypeID() { return .boolean }
            return CFNumberIsFloatType(unsafeBitCast(number, to: CFNumber.self)) ? .real : .integer
        }
        if value is Date { return .date }
        if value is Data { return .data }
        if value is [String: Any] { return .dictionary }
        if value is [Any] { return .array }
        return .string
    }

    func parse(_ text: String) throws -> Any {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        switch self {
        case .string: return text
        case .integer:
            if let value = Int64(trimmed) { return NSNumber(value: value) }
            // Binary plists can also contain unsigned 64-bit identifiers.
            guard let value = UInt64(trimmed) else { throw GestaltFailure("Enter a valid whole number.") }
            return NSNumber(value: value)
        case .real:
            guard let value = Double(trimmed), value.isFinite else { throw GestaltFailure("Enter a finite decimal number.") }
            return NSNumber(value: value)
        case .boolean:
            switch trimmed.lowercased() {
            case "true", "1": return NSNumber(value: true)
            case "false", "0": return NSNumber(value: false)
            default: throw GestaltFailure("Use true or false for a Boolean value.")
            }
        case .date:
            // The formatter can accept a valid date prefix and ignore trailing
            // text. Field edits must consume the complete value the user entered.
            let pattern = #"^[0-9]{4}-[0-9]{2}-[0-9]{2}[Tt][0-9]{2}:[0-9]{2}:[0-9]{2}(?:\.[0-9]+)?(?:[Zz]|[+-][0-9]{2}:?[0-9]{2})$"#
            guard trimmed.range(of: pattern, options: .regularExpression) != nil else {
                throw GestaltFailure("Enter an ISO 8601 date, such as 2026-11-09T12:00:00Z.")
            }
            let formatter = ISO8601DateFormatter()
            formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
            if let value = formatter.date(from: trimmed) { return value }
            formatter.formatOptions = [.withInternetDateTime]
            guard let value = formatter.date(from: trimmed) else { throw GestaltFailure("Enter an ISO 8601 date, such as 2026-11-09T12:00:00Z.") }
            return value
        case .data:
            guard let value = Data(base64Encoded: trimmed.filter { !$0.isWhitespace }) else { throw GestaltFailure("Enter valid Base64 data.") }
            return value
        case .array, .dictionary:
            // An XML plist fragment preserves nested Data, Boolean and integer types.
            let xml = "<?xml version=\"1.0\" encoding=\"UTF-8\"?><plist version=\"1.0\">\(text)</plist>"
            guard let value = try? PropertyListSerialization.propertyList(from: Data(xml.utf8), options: [], format: nil),
                  (self == .array && value is [Any]) || (self == .dictionary && value is [String: Any]) else {
                throw GestaltFailure("Enter an XML plist array or dictionary fragment.")
            }
            return value
        }
    }

    func text(for value: Any) -> String {
        switch self {
        case .boolean: return (value as? NSNumber)?.boolValue == true ? "true" : "false"
        case .date:
            let formatter = ISO8601DateFormatter()
            formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
            return (value as? Date).map { formatter.string(from: $0) } ?? ""
        case .data: return (value as? Data)?.base64EncodedString() ?? ""
        case .array, .dictionary:
            guard let data = try? PropertyListSerialization.data(fromPropertyList: value, format: .xml, options: 0),
                  let xml = String(data: data, encoding: .utf8),
                  let start = xml.range(of: "<plist version=\"1.0\">"),
                  let end = xml.range(of: "</plist>", options: .backwards) else { return "" }
            return String(xml[start.upperBound..<end.lowerBound]).trimmingCharacters(in: .whitespacesAndNewlines)
        default: return String(describing: value)
        }
    }
}

enum GestaltKeys {
    static let group = "group.com.huami.gestultx" // Keep the existing provisioned App Group.
    static let devicePath = "/private/var/containers/Shared/SystemGroup/systemgroup.com.apple.mobilegestaltcache/Library/Caches/com.apple.MobileGestalt.plist"
    static let artwork = "oPeik/9e8lQWMszEjbPzng"
    static let regionCode = "h63QSdBCiT/z0WU6rdQv6Q"
    static let regionInfo = "zHeENZu+wbg7PUprwNwBWg"
    static let legacyRegionInfo = "yK+xavymRGZ3xWc1tb8XDg"
    static let productType = "h9jDsbgj7xIVeIQ8S3/X3Q"
    static let modelNumber = "97JDvERpVwO+GHtthIh7hA"
    static let hardwareModel = "oYicEKzVTz4/CxxE05pEgQ"
    static let cpu = "5pYKlGnYYBzGvAlIU8RjEQ"
    static let siriMode = "a3n5T9sFtlyQ74NEp9ESxg"
    static let hardwareIdentity = [productType, hardwareModel, cpu, modelNumber]
}

struct GestaltDocument: @unchecked Sendable {
    private(set) var root: [String: Any]
    var extra: [String: Any] { root["CacheExtra"] as? [String: Any] ?? [:] }
    var cacheUUID: String? { root["CacheUUID"] as? String }
    func matchesCacheUUID(_ uuid: String) -> Bool { cacheUUID?.caseInsensitiveCompare(uuid) == .orderedSame }
    var artwork: [String: Any] { extra[GestaltKeys.artwork] as? [String: Any] ?? [:] }
    var canEditArtwork: Bool { extra[GestaltKeys.artwork] == nil || extra[GestaltKeys.artwork] is [String: Any] }

    init(data: Data) throws {
        guard let root = try PropertyListSerialization.propertyList(from: data, options: [], format: nil) as? [String: Any],
              root["CacheExtra"] is [String: Any] else { throw GestaltFailure("Choose a MobileGestalt plist with a CacheExtra dictionary.") }
        self.root = root
    }

    mutating func set(_ value: Any?, for key: String) {
        var updated = extra
        updated[key] = value
        root["CacheExtra"] = updated
    }

    mutating func setCacheOptions(_ flags: CachedOptionFlags, using resolvedLayout: MobileGestaltCacheLayout? = nil) throws {
        let layout = try resolvedLayout ?? MobileGestaltCacheLayout.resolve(in: self)
        var data = try DeviceCacheOptions.validatedData(in: self, using: layout)
        data[layout.greenTeaOffset] = flags.greenTea ? 1 : 0
        data[layout.notGreenTeaOffset] = flags.notGreenTea ? 1 : 0
        root["CacheData"] = data
    }

    mutating func setWAPI(_ enabled: Bool, using resolvedLayout: MobileGestaltCacheLayout? = nil) throws {
        let layout = try resolvedLayout ?? MobileGestaltCacheLayout.resolve(in: self)
        _ = try DeviceCacheOptions.wapi(in: self, using: layout)
        guard let offset = layout.wapiOffset, var data = root["CacheData"] as? Data else { return }
        data[offset] = enabled ? 1 : 0
        root["CacheData"] = data
    }

    mutating func preservePendingCacheData(_ pending: Self, comparedTo original: Self) {
        // Restoring an unrelated CacheExtra preset must retain staged cache edits.
        // The complete edit is validated again by GestaltFileStore before writing.
        if pending.root["CacheData"] as? Data != original.root["CacheData"] as? Data {
            root["CacheData"] = pending.root["CacheData"]
        }
    }

    mutating func applyRegion(code: String, salesSuffix: String? = nil) {
        set(code, for: GestaltKeys.regionCode)
        // A code-only edit must leave both sales-region suffix fields untouched.
        guard let salesSuffix else { return }
        let present = [GestaltKeys.regionInfo, GestaltKeys.legacyRegionInfo].filter { extra[$0] != nil }
        for key in present.isEmpty ? [GestaltKeys.regionInfo] : present { set(salesSuffix, for: key) }
    }

    mutating func applyModel(_ model: ModelPreset?) {
        guard let model, model.id != "keep" else { return }
        set(model.value, for: GestaltKeys.modelNumber)
    }

    mutating func applyRegion(salesRegion: RegionPreset?, regionCode: RegionPreset?) {
        let sales = salesRegion.flatMap { $0.id == "keep" ? nil : $0 }
        let standaloneCode = regionCode.flatMap { $0.id == "keep" ? nil : $0 }
        guard let code = standaloneCode?.code ?? sales?.code else { return }
        applyRegion(code: code, salesSuffix: sales?.info)
    }

    @discardableResult
    mutating func setArtwork(_ value: Any, for key: String) -> Bool {
        // Never replace an existing malformed artwork value and silently lose its data.
        guard canEditArtwork else { return false }
        var updated = artwork
        updated[key] = value
        set(updated, for: GestaltKeys.artwork)
        return true
    }

    func encoded() throws -> Data {
        guard PropertyListSerialization.propertyList(root, isValidFor: .binary) else { throw GestaltFailure("The edited document is not a valid property list.") }
        return try PropertyListSerialization.data(fromPropertyList: root, format: .binary, options: 0)
    }

    static func valuesEqual(_ a: Any, _ b: Any) -> Bool {
        let kind = PlistValueKind.detect(a)
        guard kind == PlistValueKind.detect(b) else { return false }
        switch kind {
        case .dictionary:
            guard let left = a as? [String: Any], let right = b as? [String: Any], left.count == right.count else { return false }
            // Equal counts plus a successful lookup for every left key prove
            // the key sets match, without allocating two temporary Sets.
            return left.allSatisfy { key, value in right[key].map { valuesEqual(value, $0) } ?? false }
        case .array:
            guard let left = a as? [Any], let right = b as? [Any], left.count == right.count else { return false }
            return zip(left, right).allSatisfy { valuesEqual($0.0, $0.1) }
        case .integer:
            // int64Value wraps unsigned values above Int64.max (for example,
            // UInt64.max becomes -1). Compare the full numeric values without
            // allocating two decimal strings for every integer in the plist.
            guard let left = a as? NSNumber, let right = b as? NSNumber else { return false }
            return left.compare(right) == .orderedSame
        case .real:
            guard let left = (a as? NSNumber)?.doubleValue,
                  let right = (b as? NSNumber)?.doubleValue else { return false }
            // NaN is a valid plist real. IEEE arithmetic equality is not
            // reflexive for it, but an unchanged stored value must compare equal.
            return left == right || (left.isNaN && right.isNaN)
        case .boolean: return (a as? NSNumber)?.boolValue == (b as? NSNumber)?.boolValue
        case .data: return (a as? Data) == (b as? Data)
        case .date: return (a as? Date) == (b as? Date)
        case .string: return (a as? String) == (b as? String)
        }
    }
    func matches(_ other: Self) -> Bool { Self.valuesEqual(root, other.root) }

    func matchesIdentity(_ other: Self) -> Bool {
        let identityKeys = ["re6Zb+zwFKJNlkQTUeT+/w", "VasUgeSzVyHdB27g2XpN0g"]
        for key in identityKeys {
            if let a = extra[key] as? String, let b = other.extra[key] as? String, a != b { return false }
        }
        return true
    }

    func preservesDeviceIdentity(of original: Self) -> Bool {
        // Keep each actual field and its plist type unchanged. Normalizing an
        // identifier here would also permit edits that invalidate saved history.
        let keys = ["UniqueDeviceID", "re6Zb+zwFKJNlkQTUeT+/w",
                    "SerialNumber", "VasUgeSzVyHdB27g2XpN0g",
                    "UniqueChipID", "TF31PAB6aO8KAbPyNKSxKA"]
        for key in keys {
            switch (original.extra[key], extra[key]) {
            case (nil, nil): continue
            case (let before?, let after?) where Self.valuesEqual(before, after): continue
            default: return false
            }
        }
        return true
    }
}

enum DocumentSource: String, Codable, Sendable { case device, local }
struct OriginalField: @unchecked Sendable {
    // A stored nil means the field was absent. It must not fall back to the
    // now-modified document's value when resolving a restore.
    let value: Any?
    var plist: [String: Any] {
        var entry: [String: Any] = ["exists": value != nil]
        if let value { entry["value"] = value }
        return entry
    }
}
struct DocumentSnapshot: @unchecked Sendable {
    let data: Data
    let document: GestaltDocument
    let source: DocumentSource
    let name: String
    var originals: [String: OriginalField] = [:]
    var cachedOptionsOriginal: CachedOptionsOriginal?
    var wapiOriginal: WAPIOriginal?

    func originalWAPI() throws -> Bool {
        if let wapiOriginal { return try wapiOriginal.value(in: document) }
        return try DeviceCacheOptions.wapi(in: document)
    }

    func originalCachedOptionFlags() throws -> CachedOptionFlags {
        if let cachedOptionsOriginal { return try cachedOptionsOriginal.flags(in: document) }
        // No history means the loaded values are the baseline, not a guessed restriction.
        return try DeviceCacheOptions.flags(in: document)
    }

    func recordingOriginals(to edited: GestaltDocument) -> OriginalValues {
        var audio = cachedOptionsOriginal
        if audio == nil, let before = try? CachedOptionsOriginal(document: document),
           let after = try? DeviceCacheOptions.flags(in: edited), before.flags != after {
            audio = before
        }
        var wapi = wapiOriginal
        if wapi == nil, let before = try? WAPIOriginal(document: document),
           let after = try? DeviceCacheOptions.wapi(in: edited), before.enabled != after { wapi = before }
        return OriginalValues(fields: recordingChanges(to: edited), cachedOptions: audio, wapi: wapi)
    }

    func originalValue(for key: String) -> Any? {
        if let original = originals[key] { return original.value }
        return document.extra[key]
    }

    func recordingChanges(to edited: GestaltDocument) -> [String: OriginalField] {
        var recorded = originals
        let before = document.extra, after = edited.extra
        for key in Set(before.keys).union(after.keys) where recorded[key] == nil {
            switch (before[key], after[key]) {
            case (nil, nil): continue
            case (let a?, let b?) where GestaltDocument.valuesEqual(a, b): continue
            default: recorded[key] = OriginalField(value: before[key])
            }
        }
        return recorded
    }

    func rebasingPendingEdits(_ pending: GestaltDocument, onto updated: GestaltDocument,
                              excluding keys: Set<String>, preservingCacheData: Bool = true) -> GestaltDocument {
        var result = updated
        if preservingCacheData { result.preservePendingCacheData(pending, comparedTo: document) }
        let before = document.extra, staged = pending.extra
        for key in Set(before.keys).union(staged.keys) where !keys.contains(key) {
            switch (before[key], staged[key]) {
            case (nil, nil): continue
            case (let a?, let b?) where GestaltDocument.valuesEqual(a, b): continue
            default: result.set(staged[key], for: key)
            }
        }
        return result
    }
}
struct OriginalValues {
    var fields: [String: OriginalField] = [:]
    var cachedOptions: CachedOptionsOriginal?
    var wapi: WAPIOriginal?
    // A failed legacy migration must not later use backups created after the
    // failure as evidence of the original values for this layout.
    var unavailableCacheOriginals: [String: Set<String>] = [:]
}

struct BackupRecord: Identifiable, Codable, Sendable {
    let id: UUID
    let date: Date
    let reason: String
    let source: DocumentSource
    let deviceID: String
    let byteCount: Int
    /// A name chosen by the user. Records saved before renaming existed have none.
    var name: String?
    let sha256: String?
    var filename: String { id.uuidString + ".plist" }

    init(id: UUID, date: Date, reason: String, source: DocumentSource, deviceID: String, byteCount: Int, sha256: String? = nil) {
        self.id = id; self.date = date; self.reason = reason; self.source = source
        self.deviceID = deviceID; self.byteCount = byteCount; self.sha256 = sha256
    }
}

/// The result of adding a backup archive to the library.
struct BackupArchiveImport: @unchecked Sendable {
    var added = 0
    var alreadyPresent = 0
    var invalid = 0
    var originalsRestored = false
    var originalsKept = false
    var settings: [String: Any] = [:]
}

enum BackupArchive {
    static let rootKey = "GestaltXBackupArchive"
    static let maximumByteCount = 256 * 1024 * 1024

    /// Wraps an archive payload. Archives are not signed; the empty tag keeps the file readable by earlier versions,
    /// which treat it as an archive from another installation.
    static func file(payload: Data) throws -> Data {
        try PropertyListSerialization.data(fromPropertyList: [rootKey: ["version": 1, "payload": payload, "tag": Data()]],
                                           format: .binary, options: 0)
    }
    /// Returns the payload when `data` is a GestaltX backup archive, or nil for any other plist.
    /// The tag written by earlier versions is ignored.
    static func payload(of data: Data) throws -> Data? {
        guard let root = try? PropertyListSerialization.propertyList(from: data, options: [], format: nil) as? [String: Any],
              let archive = root[rootKey] else { return nil }
        guard let archive = archive as? [String: Any], archive["version"] as? Int == 1,
              let payload = archive["payload"] as? Data else {
            throw GestaltFailure("This backup archive could not be read.")
        }
        return payload
    }
}

actor GestaltFileStore {
    private let deviceURL: URL
    private let backupDirectory: URL
    private let deviceID: String
    private let acquire: @Sendable () throws -> Int64
    private let release: @Sendable (Int64) -> Void
    private let writeData: @Sendable (Data, URL) throws -> Void
    private let removeBackupItem: @Sendable (URL) throws -> Void
    private let eventSink: @Sendable (String) -> Void

    init(deviceURL: URL, backupDirectory: URL, deviceID: String,
         acquire: @escaping @Sendable () throws -> Int64,
         release: @escaping @Sendable (Int64) -> Void,
         writeData: @escaping @Sendable (Data, URL) throws -> Void = { try $0.write(to: $1) },
         removeBackupItem: @escaping @Sendable (URL) throws -> Void = { try FileManager.default.removeItem(at: $0) },
         eventSink: @escaping @Sendable (String) -> Void = { _ in }) {
        self.deviceURL = deviceURL; self.backupDirectory = backupDirectory; self.deviceID = deviceID
        self.acquire = acquire; self.release = release; self.writeData = writeData; self.eventSink = eventSink
        self.removeBackupItem = removeBackupItem
    }

    private func withAccess<T>(_ operation: () throws -> T) throws -> T {
        eventSink("Access: requesting sandbox extension")
        let handle = try acquire()
        guard handle >= 0 else { throw GestaltFailure("MobileGestalt access was denied. Check the OS version and App Group signing.") }
        defer { release(handle); eventSink("Access: extension scope ended") }
        do { return try operation() }
        catch { eventSink("Access operation failed: " + error.localizedDescription); throw error }
    }

    func loadDevice() throws -> DocumentSnapshot {
        try withAccess {
            let data = try Data(contentsOf: deviceURL)
            eventSink("Read: \(data.count) bytes; validating plist")
            let document = try GestaltDocument(data: data)
            let originals = try loadOriginals(for: document)
            if try !backups().contains(where: { $0.source == .device && $0.deviceID == deviceID }) {
                var baseline = document
                for (key, original) in originals.fields { baseline.set(original.value, for: key) }
                if let audio = originals.cachedOptions, let flags = try? audio.flags(in: baseline) {
                    try baseline.setCacheOptions(flags)
                }
                if let wapi = originals.wapi, let value = try? wapi.value(in: baseline) { try baseline.setWAPI(value) }
                let hasOriginals = !originals.fields.isEmpty || originals.cachedOptions != nil || originals.wapi != nil
                let initialData = hasOriginals ? try baseline.encoded() : data
                try saveBackup(initialData, source: .device, reason: hasOriginals ? "Original values snapshot" : "Initial backup")
            }
            return DocumentSnapshot(data: data, document: document, source: .device, name: "MobileGestalt",
                                    originals: originals.fields, cachedOptionsOriginal: originals.cachedOptions, wapiOriginal: originals.wapi)
        }
    }

    func loadLocal(data: Data, name: String) throws -> DocumentSnapshot {
        DocumentSnapshot(data: data, document: try GestaltDocument(data: data), source: .local, name: name)
    }

    func backups() throws -> [BackupRecord] {
        guard FileManager.default.fileExists(atPath: backupDirectory.path) else { return [] }
        return try FileManager.default.contentsOfDirectory(at: backupDirectory, includingPropertiesForKeys: nil)
            .filter { $0.pathExtension == "json" }
            .compactMap { url -> BackupRecord? in
                guard let record = try? JSONDecoder().decode(BackupRecord.self, from: Data(contentsOf: url)),
                      UUID(uuidString: url.deletingPathExtension().lastPathComponent) == record.id,
                      FileManager.default.fileExists(atPath: backupDirectory.appendingPathComponent(record.filename).path) else { return nil }
                return record
            }.sorted { $0.date > $1.date }
    }

    private var originalsURL: URL { backupDirectory.appendingPathComponent("OriginalValues.plist") }

    private func identity(of document: GestaltDocument) -> [String: String] {
        var identity: [String: String] = [:]
        for key in ["re6Zb+zwFKJNlkQTUeT+/w", "VasUgeSzVyHdB27g2XpN0g"] {
            if let value = document.extra[key] as? String { identity[key] = value }
        }
        return identity
    }

    private func loadOriginals(for document: GestaltDocument) throws -> OriginalValues {
        guard FileManager.default.fileExists(atPath: originalsURL.path) else {
            let recovered = try recoverOriginals(from: document)
            if !recovered.fields.isEmpty || recovered.cachedOptions != nil || recovered.wapi != nil {
                try saveOriginals(recovered, for: document)
            }
            return recovered
        }
        guard let data = try? Data(contentsOf: originalsURL),
              let plist = try? PropertyListSerialization.propertyList(from: data, options: [], format: nil) as? [String: Any],
              plist["version"] as? Int == 1,
              let savedID = plist["deviceID"] as? String,
              let savedIdentity = plist["identity"] as? [String: String],
              let values = plist["values"] as? [String: [String: Any]] else {
            throw GestaltFailure("Original values could not be read. No system changes were made.")
        }
        guard savedID == deviceID, savedIdentity.allSatisfy({ document.extra[$0.key] as? String == $0.value }) else {
            throw GestaltFailure("The original-value record belongs to a different device.")
        }
        var originals: [String: OriginalField] = [:]
        for (key, entry) in values {
            guard let exists = entry["exists"] as? Bool, exists == (entry["value"] != nil) else {
                throw GestaltFailure("Original values could not be read. No system changes were made.")
            }
            originals[key] = OriginalField(value: entry["value"])
        }
        var audio: CachedOptionsOriginal?
        if let entry = plist["faceTimeAudio"] {
            guard let bytes = entry as? Data,
                  let decoded = try? PropertyListDecoder().decode(CachedOptionsOriginal.self, from: bytes) else {
                throw GestaltFailure("Original values could not be read. No system changes were made.")
            }
            audio = decoded
        }
        var wapi: WAPIOriginal?
        if let entry = plist["wapi"] {
            guard let bytes = entry as? Data,
                  let decoded = try? PropertyListDecoder().decode(WAPIOriginal.self, from: bytes) else {
                throw GestaltFailure("Original values could not be read. No system changes were made.")
            }
            wapi = decoded
        }
        // Recover absent entries once for legacy journals, then migrate any
        // saved cache values that belong to a different system generation.
        let needsMigration = plist["cacheHistoryRecovered"] as? Bool != true
        if needsMigration && (audio == nil || wapi == nil) {
            let recovered = try recoverOriginals(from: document)
            audio = audio ?? recovered.cachedOptions
            wapi = wapi ?? recovered.wapi
        }
        var unavailable: [String: Set<String>] = [:]
        if let stored = plist["unavailableCacheOriginals"] as? [String: Any] {
            for (key, value) in stored {
                // Read the earlier single-UUID representation as a one-item set.
                if let uuid = value as? String { unavailable[key] = [uuid] }
                else if let uuids = value as? [String] { unavailable[key] = Set(uuids) }
                else { throw GestaltFailure("Original values could not be read. No system changes were made.") }
            }
        }
        let currentUUID = document.cacheUUID ?? ""
        let migrateAudio = audio.map { $0.layoutUUID.caseInsensitiveCompare(currentUUID) != .orderedSame } == true && !(unavailable["faceTimeAudio"]?.contains { $0.caseInsensitiveCompare(currentUUID) == .orderedSame } ?? false)
        let migrateWAPI = wapi.map { $0.layoutUUID.caseInsensitiveCompare(currentUUID) != .orderedSame } == true && !(unavailable["wapi"]?.contains { $0.caseInsensitiveCompare(currentUUID) == .orderedSame } ?? false)
        if migrateAudio || migrateWAPI {
            let baseline = try recoverCacheBaseline(from: document)
            if migrateAudio {
                if let recovered = baseline.cachedOptions { audio = recovered }
                else { unavailable["faceTimeAudio", default: []].insert(currentUUID) }
            }
            if migrateWAPI {
                if let recovered = baseline.wapi { wapi = recovered }
                else { unavailable["wapi", default: []].insert(currentUUID) }
            }
            // Preserve the complete legacy record before updating either its
            // cache values or the fact that their original state is unavailable.
            try archiveOriginals(data)
        }
        let state = OriginalValues(fields: originals, cachedOptions: audio, wapi: wapi, unavailableCacheOriginals: unavailable)
        if needsMigration || migrateAudio || migrateWAPI { try saveOriginals(state, for: document) }
        return state
    }

    private func matchesCacheGeneration(_ document: GestaltDocument, _ current: GestaltDocument) -> Bool {
        for key in ["CacheUUID", "CacheVersion"] {
            switch (document.root[key], current.root[key]) {
            case (nil, nil): continue
            case (let old as String, let live as String)
                where key == "CacheUUID" && old.caseInsensitiveCompare(live) == .orderedSame: continue
            case (let old?, let live?) where GestaltDocument.valuesEqual(old, live): continue
            default: return false
            }
        }
        switch (document.root["CacheData"], current.root["CacheData"]) {
        case (nil, nil): return true
        case (let old as Data, let live as Data): return old.count == live.count
        default: return false
        }
    }

    private func recoverCacheBaseline(from current: GestaltDocument) throws -> OriginalValues {
        let records = try backups().filter {
            $0.source == .device && $0.deviceID == deviceID && ["Before applying", "Before restoring"].contains($0.reason)
        }.sorted { $0.date < $1.date }
        for record in records {
            // If an earlier payload cannot be verified, its layout and baseline
            // are unknown. Do not guess from a later, potentially modified file.
            guard let data = try? backupData(record), let document = try? GestaltDocument(data: data) else { return OriginalValues() }
            guard document.matchesIdentity(current), matchesCacheGeneration(document, current) else { continue }
            return OriginalValues(cachedOptions: try? CachedOptionsOriginal(document: document),
                                  wapi: try? WAPIOriginal(document: document))
        }
        return OriginalValues()
    }

    private func archiveOriginals(_ data: Data) throws {
        let url = backupDirectory.appendingPathComponent("OriginalValues-" + backupDigest(data) + ".plist")
        do {
            if !FileManager.default.fileExists(atPath: url.path) { try data.write(to: url, options: .atomic) }
            guard try Data(contentsOf: url) == data else { throw GestaltFailure("Original values could not be saved and verified. No system write was started.") }
        } catch { throw GestaltFailure("Original values could not be saved and verified. No system write was started.") }
    }

    private func recoverOriginals(from current: GestaltDocument) throws -> OriginalValues {
        var isDirectory: ObjCBool = false
        guard FileManager.default.fileExists(atPath: backupDirectory.path, isDirectory: &isDirectory), isDirectory.boolValue else { return OriginalValues() }
        let records = try backups().filter {
            $0.source == .device && $0.deviceID == deviceID && ["Before applying", "Before restoring"].contains($0.reason)
        }.sorted { $0.date < $1.date }
        var previous: GestaltDocument?
        var originals = OriginalValues()
        for record in records {
            eventSink("Original values: reading backup " + record.id.uuidString)
            let document = try GestaltDocument(data: backupData(record))
            guard document.matchesIdentity(current), matchesCacheGeneration(document, current) else { continue }
            if let previous {
                originals = DocumentSnapshot(data: Data(), document: previous, source: .device, name: "",
                                             originals: originals.fields, cachedOptionsOriginal: originals.cachedOptions, wapiOriginal: originals.wapi)
                    .recordingOriginals(to: document)
            }
            previous = document
        }
        if let previous {
            originals = DocumentSnapshot(data: Data(), document: previous, source: .device, name: "",
                                         originals: originals.fields, cachedOptionsOriginal: originals.cachedOptions, wapiOriginal: originals.wapi)
                .recordingOriginals(to: current)
        }
        if !originals.fields.isEmpty || originals.cachedOptions != nil || originals.wapi != nil {
            eventSink("Original values: recovered from device backups")
        }
        return originals
    }

    private func saveOriginals(_ originals: OriginalValues, for document: GestaltDocument) throws {
        var plist: [String: Any] = ["version": 1, "cacheHistoryRecovered": true,
                                   "deviceID": deviceID, "identity": identity(of: document),
                                   "values": originals.fields.mapValues(\.plist)]
        do {
            if !originals.unavailableCacheOriginals.isEmpty {
                plist["unavailableCacheOriginals"] = originals.unavailableCacheOriginals.mapValues { $0.sorted() }
            }
            if let audio = originals.cachedOptions { plist["faceTimeAudio"] = try PropertyListEncoder().encode(audio) }
            if let wapi = originals.wapi { plist["wapi"] = try PropertyListEncoder().encode(wapi) }
            let data = try PropertyListSerialization.data(fromPropertyList: plist, format: .binary, options: 0)
            try data.write(to: originalsURL, options: .atomic)
            guard try Data(contentsOf: originalsURL) == data else {
                throw GestaltFailure("Original values could not be saved and verified. No system write was started.")
            }
            eventSink("Original values: fields and cache flags saved and verified")
        } catch {
            throw GestaltFailure("Original values could not be saved and verified. No system write was started.")
        }
    }

    @discardableResult
    private func saveBackup(_ data: Data, source: DocumentSource, reason: String) throws -> BackupRecord {
        _ = try GestaltDocument(data: data)
        try FileManager.default.createDirectory(at: backupDirectory, withIntermediateDirectories: true)
        let record = BackupRecord(id: UUID(), date: Date(), reason: reason, source: source, deviceID: deviceID,
                                  byteCount: data.count, sha256: backupDigest(data))
        let url = backupDirectory.appendingPathComponent(record.filename)
        try data.write(to: url, options: .atomic)
        // A failed backup must stop a write. Verify the backup before creating its metadata.
        guard try Data(contentsOf: url) == data else { throw GestaltFailure("The backup could not be verified. No system write was started.") }
        try JSONEncoder().encode(record).write(to: backupDirectory.appendingPathComponent(record.id.uuidString + ".json"), options: .atomic)
        eventSink("Backup: \(data.count) bytes saved and verified")
        return record
    }

    /// Backs up the live device file, independent of the document currently open.
    func backupDevice() throws {
        _ = try withAccess { try saveBackup(Data(contentsOf: deviceURL), source: .device, reason: "Manual backup") }
    }

    /// Deletes the device MobileGestalt cache so the system regenerates it from the
    /// mainboard's factory data (SysCfg) on the next boot. A verified backup of the
    /// current file is saved first. If the delete is denied, nothing is changed.
    @discardableResult
    func rebuildFromSystem() throws -> BackupRecord {
        try withAccess {
            let current = try Data(contentsOf: deviceURL)
            let record = try saveBackup(current, source: .device, reason: "Before cache rebuild")
            eventSink("Rebuild: removing \(current.count)-byte device cache")
            do {
                try FileManager.default.removeItem(at: deviceURL)
            } catch {
                eventSink("Rebuild: delete failed: " + error.localizedDescription)
                throw GestaltFailure("The cache file could not be deleted. The device was not changed. The signed app's sandbox extension may not allow deletion on this OS version.")
            }
            guard !FileManager.default.fileExists(atPath: deviceURL.path) else {
                throw GestaltFailure("The cache file could not be deleted. The device was not changed.")
            }
            eventSink("Rebuild: device cache removed; restart to regenerate")
            return record
        }
    }

    /// Saves an imported plist as a device backup. Its source is not verified; the user confirms it.
    /// Imports are only ever added to the backup library; restoring is a separate step, which still checks
    /// the device identifiers and system cache layout.
    @discardableResult
    func saveImport(_ data: Data) throws -> BackupRecord {
        try saveBackup(data, source: .device, reason: "Imported")
    }

    func backupData(_ record: BackupRecord) throws -> Data {
        let data = try Data(contentsOf: backupDirectory.appendingPathComponent(record.filename))
        // Older metadata has no digest, but its recorded size is still checked.
        // New backups also detect replacement by another same-size valid plist.
        guard data.count == record.byteCount,
              record.sha256.map({ $0 == backupDigest(data) }) ?? true else {
            throw GestaltFailure("The backup could not be verified. No system write was started.")
        }
        _ = try GestaltDocument(data: data)
        return data
    }

    /// Renames a backup. An empty name clears it. Only the metadata changes, never the backup bytes.
    @discardableResult
    func renameBackup(_ record: BackupRecord, to name: String) throws -> BackupRecord {
        let metadata = backupDirectory.appendingPathComponent(record.id.uuidString + ".json")
        guard var current = try? JSONDecoder().decode(BackupRecord.self, from: Data(contentsOf: metadata)), current.id == record.id else {
            throw GestaltFailure("This backup could not be found. Refresh the list and try again.")
        }
        let trimmed = String(name.trimmingCharacters(in: .whitespacesAndNewlines).filter { !$0.isNewline }.prefix(100))
        current.name = trimmed.isEmpty ? nil : trimmed
        try JSONEncoder().encode(current).write(to: metadata, options: .atomic)
        return current
    }

    /// Everything needed to rebuild the backup library after reinstalling: each record with its exact
    /// bytes, the original-value record, and the given app settings.
    func archivePayload(settings: [String: Any]) throws -> Data {
        var entries: [[String: Any]] = []
        for record in try backups() {
            entries.append(["record": try JSONEncoder().encode(record), "data": try backupData(record)])
        }
        var payload: [String: Any] = ["version": 1, "created": Date(), "deviceID": deviceID, "backups": entries, "settings": settings]
        if FileManager.default.fileExists(atPath: originalsURL.path) { payload["originalValues"] = try Data(contentsOf: originalsURL) }
        return try PropertyListSerialization.data(fromPropertyList: payload, format: .binary, options: 0)
    }

    /// Adds an archive's backups to the library without replacing anything already there, rebound to this
    /// installation with their source and name. The archive's source is not verified; the user confirms it.
    func importArchive(_ payload: Data) throws -> BackupArchiveImport {
        guard let archive = try? PropertyListSerialization.propertyList(from: payload, options: [], format: nil) as? [String: Any],
              archive["version"] as? Int == 1, let entries = archive["backups"] as? [[String: Any]] else {
            throw GestaltFailure("This backup archive could not be read.")
        }
        var result = BackupArchiveImport(settings: archive["settings"] as? [String: Any] ?? [:])
        let existing = Set(try backups().map(\.id))
        try FileManager.default.createDirectory(at: backupDirectory, withIntermediateDirectories: true)
        for entry in entries {
            guard let json = entry["record"] as? Data, let data = entry["data"] as? Data,
                  let record = try? JSONDecoder().decode(BackupRecord.self, from: json),
                  (try? GestaltDocument(data: data)) != nil else { result.invalid += 1; continue }
            if existing.contains(record.id) { result.alreadyPresent += 1; continue }
            var copy = BackupRecord(id: record.id, date: record.date, reason: record.reason, source: record.source,
                                    deviceID: deviceID, byteCount: data.count, sha256: backupDigest(data))
            copy.name = record.name
            let url = backupDirectory.appendingPathComponent(copy.filename)
            try data.write(to: url, options: .atomic)
            guard try Data(contentsOf: url) == data else { throw GestaltFailure("The backup could not be verified. No system write was started.") }
            try JSONEncoder().encode(copy).write(to: backupDirectory.appendingPathComponent(copy.id.uuidString + ".json"), options: .atomic)
            result.added += 1
        }
        if let journal = archive["originalValues"] as? Data {
            if FileManager.default.fileExists(atPath: originalsURL.path) {
                // The current record reflects this installation's writes; never replace it.
                result.originalsKept = true
            } else if var plist = try? PropertyListSerialization.propertyList(from: journal, options: [], format: nil) as? [String: Any],
                      plist["version"] as? Int == 1, let identity = plist["identity"] as? [String: String],
                      // Reading the device refuses a record for other identifiers, so only restore one that fits.
                      let live = try? withAccess({ try GestaltDocument(data: Data(contentsOf: deviceURL)) }),
                      identity.allSatisfy({ live.extra[$0.key] as? String == $0.value }) {
                plist["deviceID"] = deviceID
                let data = try PropertyListSerialization.data(fromPropertyList: plist, format: .binary, options: 0)
                try data.write(to: originalsURL, options: .atomic)
                result.originalsRestored = true
            }
        }
        eventSink("Archive: \(result.added) added, \(result.alreadyPresent) already present")
        return result
    }

    private func backupDigest(_ data: Data) -> String {
        SHA256.hash(data: data).map { String(format: "%02x", $0) }.joined()
    }

    func deleteBackup(_ record: BackupRecord) throws {
        // Keep the listing metadata until the payload is gone. If removal is
        // denied, the complete backup must remain visible and recoverable.
        do { try removeBackupItem(backupDirectory.appendingPathComponent(record.filename)) }
        catch let error as CocoaError where error.code == .fileNoSuchFile {
            // A previous attempt may have removed the payload but failed to
            // remove metadata. Only this exact absence permits cleanup to resume.
        }
        try removeBackupItem(backupDirectory.appendingPathComponent(record.id.uuidString + ".json"))
    }

    /// Writes an owned backup to the device. The backup must belong to this
    /// installation, match the device identity and use the same system cache layout.
    func restore(_ record: BackupRecord, onto live: DocumentSnapshot) throws -> DocumentSnapshot {
        guard live.source == .device else { throw GestaltFailure("Read MobileGestalt on this device before restoring a backup.") }
        guard record.source == .device, record.deviceID == deviceID else {
            throw GestaltFailure("This backup does not belong to this device. Open it as a local file instead.")
        }
        let restored = try GestaltDocument(data: backupData(record))
        guard restored.matchesIdentity(live.document) else {
            throw GestaltFailure("This backup does not belong to this device. Open it as a local file instead.")
        }
        try Self.requireSameLayout(restored, live.document)
        return try commit(restored, expected: live, restoring: record)
    }

    /// Device ownership alone does not make an older OS cache compatible, so every restore checks the layout.
    static func requireSameLayout(_ document: GestaltDocument, _ current: GestaltDocument) throws {
        let failure = GestaltFailure("This plist uses a different system cache layout and cannot be restored.")
        guard let uuid = document.cacheUUID, !uuid.isEmpty,
              current.matchesCacheUUID(uuid),
              let data = document.root["CacheData"] as? Data,
              let currentData = current.root["CacheData"] as? Data, data.count == currentData.count else {
            throw failure
        }
        switch (document.root["CacheVersion"], current.root["CacheVersion"]) {
        case (nil, nil): break
        case (let saved?, let live?) where GestaltDocument.valuesEqual(saved, live): break
        default: throw failure
        }
    }

    private func currentData(matching expected: DocumentSnapshot) throws -> Data {
        let current = try Data(contentsOf: deviceURL)
        guard current == expected.data else { throw GestaltFailure("MobileGestalt changed since it was loaded. Refresh before applying your edits.") }
        return current
    }

    func restoreHardwareIdentity(from record: BackupRecord, expected: DocumentSnapshot,
                                 physicalProduct: String, physicalBoard: String) throws -> DocumentSnapshot {
        guard record.source == .device, record.deviceID == deviceID, record.sha256 != nil else {
            throw GestaltFailure("A verified original hardware backup matching this device and cache is required.")
        }
        let original = try GestaltDocument(data: backupData(record))
        return try restoreHardwareIdentity(from: original, expected: expected,
                                          physicalProduct: physicalProduct, physicalBoard: physicalBoard)
    }

    private func restoreHardwareIdentity(from original: GestaltDocument, expected: DocumentSnapshot,
                                        physicalProduct: String, physicalBoard: String) throws -> DocumentSnapshot {
        // Kernel identity and an ownership-verified backup are independent of the spoofed cache.
        guard expected.source == .device, !physicalProduct.isEmpty, !physicalBoard.isEmpty,
              original.extra[GestaltKeys.productType] as? String == physicalProduct,
              (original.extra[GestaltKeys.hardwareModel] as? String)?.lowercased() == physicalBoard.lowercased(),
              let cpu = Self.olderDeviceCPU(for: physicalProduct),
              original.extra[GestaltKeys.cpu] as? String == cpu,
              GestaltKeys.hardwareIdentity.allSatisfy({ (original.extra[$0] as? String)?.isEmpty == false }),
              original.preservesDeviceIdentity(of: expected.document),
              let originalCache = original.root["CacheData"] as? Data,
              originalCache == expected.document.root["CacheData"] as? Data else {
            throw GestaltFailure("A verified original hardware backup matching this device and cache is required.")
        }
        try Self.requireSameLayout(original, expected.document)
        var edited = expected.document
        for key in GestaltKeys.hardwareIdentity { edited.set(original.extra[key], for: key) }
        if edited.matches(expected.document) {
            return try withAccess {
                _ = try currentData(matching: expected)
                eventSink("Hardware restore: original hardware identity already matches")
                return expected
            }
        }
        eventSink("Hardware restore: preserving AI, Siri, region and unrelated settings")
        return try commit(edited, expected: expected, recordingRestoredHardware: true)
    }

    private static func olderDeviceCPU(for product: String) -> String? {
        // iPhone 11 through iPhone 15/15 Plus, cross-checked with libirecovery.
        switch product {
        case "iPhone12,1", "iPhone12,3", "iPhone12,5", "iPhone12,8": "t8030"
        case "iPhone13,1", "iPhone13,2", "iPhone13,3", "iPhone13,4": "t8101"
        case "iPhone14,2", "iPhone14,3", "iPhone14,4", "iPhone14,5",
             "iPhone14,6", "iPhone14,7", "iPhone14,8": "t8110"
        case "iPhone15,2", "iPhone15,3", "iPhone15,4", "iPhone15,5": "t8120"
        default: nil
        }
    }

    func commit(_ edited: GestaltDocument, expected: DocumentSnapshot, restoring record: BackupRecord? = nil,
                originallyAbsentKeys: Set<String> = [], recordingRestoredHardware: Bool = false) throws -> DocumentSnapshot {
        guard expected.source != .device || edited.preservesDeviceIdentity(of: expected.document) else {
            throw GestaltFailure("Device identity fields cannot be changed in the system plist. Open a local file to edit these fields.")
        }
        if record == nil { try DeviceCacheOptions.validateEdit(from: expected.document, to: edited) }
        guard originallyAbsentKeys.allSatisfy({ edited.extra[$0] == nil }) else {
            throw GestaltFailure("The selected added fields must be removed before applying.")
        }
        let output = try edited.encoded()
        guard expected.source == .device else {
            // Local documents are in-memory copies; saving them never touches the backup library.
            var originals = expected.recordingOriginals(to: edited)
            for key in originallyAbsentKeys { originals.fields[key] = OriginalField(value: nil) }
            return DocumentSnapshot(data: output, document: edited, source: .local, name: expected.name,
                                    originals: originals.fields, cachedOptionsOriginal: originals.cachedOptions, wapiOriginal: originals.wapi)
        }
        if let record {
            guard record.source == .device, record.deviceID == deviceID, edited.matchesIdentity(expected.document) else {
                throw GestaltFailure("This backup does not belong to this device. Open it as a local file instead.")
            }
            // Device ownership alone does not make an older OS cache compatible.
            // Apply the same layout checks to every saved backup.
            try Self.requireSameLayout(edited, expected.document)
        }
        return try withAccess {
            let current = try currentData(matching: expected)
            // A restore can be semantically identical even when the source uses
            // a different plist encoding. Validate freshness before skipping it.
            if record != nil, originallyAbsentKeys.isEmpty, edited.matches(expected.document) {
                eventSink("Restore: the device already matches this plist")
                return expected
            }
            var baseline = expected
            let saved = try loadOriginals(for: expected.document)
            // Resolve old history before creating today's pre-write backup, so
            // this current (possibly already modified) state cannot migrate it.
            try saveBackup(current, source: .device, reason: record == nil ? "Before applying" : "Before restoring")
            baseline.originals.merge(saved.fields) { _, saved in saved }
            if let audio = saved.cachedOptions { baseline.cachedOptionsOriginal = audio }
            if let wapi = saved.wapi { baseline.wapiOriginal = wapi }
            var originals = baseline.recordingOriginals(to: edited)
            if recordingRestoredHardware {
                // An external spoof may predate our history. Future Revert actions
                // must use the verified real hardware, not that first spoofed read.
                for key in GestaltKeys.hardwareIdentity {
                    originals.fields[key] = OriginalField(value: edited.extra[key])
                }
            }
            originals.unavailableCacheOriginals = saved.unavailableCacheOriginals
            // Explicitly removing a user-confirmed added field also corrects
            // old zero/one residues whose earlier origin was not recorded.
            for key in originallyAbsentKeys { originals.fields[key] = OriginalField(value: nil) }
            // Persist absence as well as typed values before the system write.
            // This record is separate from deletable full-file backups.
            try saveOriginals(originals, for: expected.document)
            guard try Data(contentsOf: deviceURL) == current else { throw GestaltFailure("MobileGestalt changed since it was loaded. Refresh before applying your edits.") }
            do {
                // Atomic replacement needs directory-create access which some extensions lack.
                // Keep the device file's existing inode; backups are already durable.
                eventSink("Write: \(output.count) bytes")
                try writeData(output, deviceURL)
                eventSink("Readback: comparing full plist and value types")
                let readback = try Data(contentsOf: deviceURL)
                guard try edited.matches(GestaltDocument(data: readback)) else { throw GestaltFailure("The write did not match the readback.") }
                eventSink("Readback: verified")
                return DocumentSnapshot(data: readback, document: edited, source: .device, name: expected.name, originals: originals.fields, cachedOptionsOriginal: originals.cachedOptions, wapiOriginal: originals.wapi)
            } catch {
                eventSink("Write/readback failed: " + error.localizedDescription)
                if let present = try? Data(contentsOf: deviceURL), present == current {
                    eventSink("Recovery: original file is still intact; nothing to restore")
                    throw GestaltFailure("The write failed. The original file was left unchanged.")
                }
                eventSink("Recovery: restoring previous bytes")
                do {
                    try current.write(to: deviceURL)
                    guard try Data(contentsOf: deviceURL) == current else { throw GestaltFailure("The original file could not be restored.") }
                } catch { throw GestaltFailure("Write verification and recovery failed. Keep the backup and recover the device file before trying again.") }
                eventSink("Recovery: previous bytes restored and verified")
                throw GestaltFailure("The write failed. The previous file was restored and verified.")
            }
        }
    }
}
