import Foundation

enum DeviceFileAccess {
    static func acquire(_ target: String) throws -> Int64 {
        #if targetEnvironment(simulator)
        throw NSError(domain: "GestaltX.DeviceAccess", code: 1,
                      userInfo: [NSLocalizedDescriptionKey: L("Device access is unavailable in the Simulator. Open a plist to explore GestaltX.")])
        #else
        // The unified access route (worse_query or splork/hotd0g, chosen in About)
        // is resolved by GXCustomizationAccess; failures are tagged in Session Log.
        let handle = GXCustomizationAccess.acquirePath(target)
        if handle >= 0 { return handle }
        if handle == GXMGTokenError.protectedGroup.rawValue {
            throw failure("Blocked on iOS 27.3 and later to protect LiveContainer's certificate and App Group data. Sign LiveContainer with an extra unused App Group, or install GestaltX standalone.")
        }
        throw failure("Device file access was denied. Check the OS version and App Group signing.")
        #endif
    }

    private static func failure(_ key: String) -> NSError {
        NSError(domain: "GestaltX.DeviceAccess", code: 1, userInfo: [NSLocalizedDescriptionKey: L(key)])
    }
}