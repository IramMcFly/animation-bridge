import Foundation
import Darwin

let bridgeVersion = "1.0.0"
let upiaAppPath = "/Library/Application Support/Adobe/Adobe Desktop Common/RemoteComponents/UPI/UnifiedPluginInstallerAgent/UnifiedPluginInstallerAgent.app"
let upiaBundleID = "com.animationbridge.upia"
let localBinLink = "/usr/local/bin/animation-bridge"

struct BridgeError: Error, CustomStringConvertible {
    let statusCode: Int
    let message: String

    init(statusCode: Int = -1, _ message: String) {
        self.statusCode = statusCode
        self.message = message
    }

    var description: String { message }
}

enum Scope {
    case user
    case system
    case custom(URL, prefix: String)

    static func defaultScope() -> Scope {
        geteuid() == 0 ? .system : .user
    }

    var adobeRoot: URL {
        switch self {
        case .user:
            return FileManager.default.homeDirectoryForCurrentUser
                .appendingPathComponent("Library/Application Support/Adobe", isDirectory: true)
        case .system:
            return URL(fileURLWithPath: "/Library/Application Support/Adobe", isDirectory: true)
        case .custom(let url, _):
            return url
        }
    }

    var uxpPrefix: String {
        switch self {
        case .user: return "$localPlugins"
        case .system: return "$systemPlugins"
        case .custom(_, let prefix): return prefix
        }
    }
}

struct HostSpec {
    let app: String
    let minVersion: String
    let maxVersion: String?
}

struct InstalledPlugin {
    let id: String
    let name: String
    let version: String
    let type: String
    let hosts: [String]
    let path: String
}

private enum ParsedPackage {
    case uxp(root: URL, id: String, name: String, version: String, hosts: [HostSpec])
    case cep(root: URL, id: String, name: String, version: String)
}

enum Installer {
    private static let fm = FileManager.default

    static func install(packagePath: String, scope: Scope) throws -> String {
        let archiveURL = URL(fileURLWithPath: packagePath).standardizedFileURL
        guard fm.isReadableFile(atPath: archiveURL.path) else {
            throw BridgeError("Package not found or unreadable: \(archiveURL.path)")
        }

        let staging = try makeTempDir()
        defer { try? fm.removeItem(at: staging) }

        try extractSafely(archive: archiveURL, to: staging)
        let pkg = try parsePackage(in: staging)

        switch pkg {
        case let .uxp(root, id, name, version, hosts):
            let safeId = try sanitizeSegment(id)
            let safeVer = try sanitizeSegment(version)
            let folderName = "\(safeId)_\(safeVer)"
            let externalDir = scope.adobeRoot.appendingPathComponent("UXP/Plugins/External", isDirectory: true)
            let targetDir = externalDir.appendingPathComponent(folderName, isDirectory: true)

            try fm.createDirectory(at: externalDir, withIntermediateDirectories: true)
            try removeExistingUXPFolders(idPrefix: safeId, in: externalDir)
            try fm.moveItem(at: root, to: targetDir)
            try applyReadablePermissions(at: targetDir)

            let pluginPathValue = "\(scope.uxpPrefix)/External/\(folderName)"
            let registryDir = scope.adobeRoot.appendingPathComponent("UXP/PluginsInfo/v1", isDirectory: true)
            try fm.createDirectory(at: registryDir, withIntermediateDirectories: true)

            var registeredFiles: [String] = []
            for host in hosts {
                let (jsonFile, hostKey) = mapHost(host.app)
                let registryFile = registryDir.appendingPathComponent(jsonFile)
                var entry: [String: Any] = [
                    "name": name,
                    "pluginId": id,
                    "versionString": version,
                    "type": "UXP",
                    "host": hostKey,
                    "status": "enabled",
                    "hostMinVersion": host.minVersion,
                    "path": pluginPathValue
                ]
                if let maxV = host.maxVersion {
                    entry["hostMaxVersion"] = maxV
                }
                try upsertRegistry(at: registryFile, pluginId: id, entry: entry)
                registeredFiles.append(jsonFile)
            }
            return "Installing extension with file path = \(packagePath)\nInstallation Successful for extension with file path = \(packagePath)"

        case let .cep(root, id, _, _):
            let safeId = try sanitizeSegment(id)
            let cepDir = scope.adobeRoot.appendingPathComponent("CEP/extensions", isDirectory: true)
            let targetDir = cepDir.appendingPathComponent(safeId, isDirectory: true)

            try fm.createDirectory(at: cepDir, withIntermediateDirectories: true)
            if fm.fileExists(atPath: targetDir.path) {
                try fm.removeItem(at: targetDir)
            }
            try fm.moveItem(at: root, to: targetDir)
            try applyReadablePermissions(at: targetDir)
            return "Installing extension with file path = \(packagePath)\nInstallation Successful for extension with file path = \(packagePath)"
        }
    }

    static func remove(target: String, scopeOverride: Scope?) throws -> String {
        var resolvedTarget = target
        let maybeURL = URL(fileURLWithPath: target)
        let ext = maybeURL.pathExtension.lowercased()
        if (ext == "ccx" || ext == "zxp" || ext == "zip"), fm.isReadableFile(atPath: maybeURL.path) {
            let staging = try makeTempDir()
            defer { try? fm.removeItem(at: staging) }
            try extractSafely(archive: maybeURL, to: staging)
            switch try parsePackage(in: staging) {
            case let .uxp(_, id, _, _, _): resolvedTarget = id
            case let .cep(_, id, _, _): resolvedTarget = id
            }
        }

        let needle = resolvedTarget.lowercased()
        var removedCount = 0

        for scope in scopesToSearch(scopeOverride) {
            let root = scope.adobeRoot
            let registryDir = root.appendingPathComponent("UXP/PluginsInfo/v1", isDirectory: true)
            let externalDir = root.appendingPathComponent("UXP/Plugins/External", isDirectory: true)

            // Remove matching entries from PluginsInfo JSON files and referenced External folders.
            if let jsonFiles = try? fm.contentsOfDirectory(at: registryDir, includingPropertiesForKeys: nil) {
                for file in jsonFiles where file.pathExtension.lowercased() == "json" {
                    let removedPaths = try removeFromRegistry(at: file, matching: needle)
                    for relPath in removedPaths {
                        if let folder = externalFolderURL(fromRegistryPath: relPath, externalDir: externalDir),
                           fm.fileExists(atPath: folder.path) {
                            try fm.removeItem(at: folder)
                            removedCount += 1
                        }
                    }
                    if !removedPaths.isEmpty {
                        removedCount += 1
                    }
                }
            }

            // Catch unregistered UXP folders in Plugins/External.
            if let extDirs = try? fm.contentsOfDirectory(at: externalDir, includingPropertiesForKeys: nil) {
                for dir in extDirs {
                    let manifestURL = dir.appendingPathComponent("manifest.json")
                    if let meta = try? parseUXPManifest(at: manifestURL),
                       meta.id.lowercased() == needle || meta.name.lowercased() == needle {
                        try fm.removeItem(at: dir)
                        removedCount += 1
                    }
                }
            }

            // Remove matching CEP extensions.
            let cepDir = root.appendingPathComponent("CEP/extensions", isDirectory: true)
            if let cepDirs = try? fm.contentsOfDirectory(at: cepDir, includingPropertiesForKeys: nil) {
                for dir in cepDirs {
                    var matched = dir.lastPathComponent.lowercased() == needle
                    if !matched,
                       let meta = try? parseCEPManifest(at: dir.appendingPathComponent("CSXS/manifest.xml")),
                       meta.id.lowercased() == needle || meta.name.lowercased() == needle {
                        matched = true
                    }
                    if matched {
                        try fm.removeItem(at: dir)
                        removedCount += 1
                    }
                }
            }
        }

        guard removedCount > 0 else {
            throw BridgeError(statusCode: -406, "Plugin not found: \(resolvedTarget)")
        }
        return "Removal Successful for extension = \(resolvedTarget)"
    }

    static func list(filterHost: String?, scopeOverride: Scope?) -> [InstalledPlugin] {
        var results: [InstalledPlugin] = []
        var seen = Set<String>()
        let hostFilter = filterHost.flatMap { $0.lowercased() == "all" ? nil : $0.lowercased() }

        for scope in scopesToSearch(scopeOverride) {
            let root = scope.adobeRoot
            let registryDir = root.appendingPathComponent("UXP/PluginsInfo/v1", isDirectory: true)
            let externalDir = root.appendingPathComponent("UXP/Plugins/External", isDirectory: true)

            if let jsonFiles = try? fm.contentsOfDirectory(at: registryDir, includingPropertiesForKeys: nil) {
                for file in jsonFiles where file.pathExtension.lowercased() == "json" {
                    guard let dict = try? readJSONDict(at: file),
                          let plugins = dict["plugins"] as? [[String: Any]] else { continue }
                    for item in plugins {
                        guard let id = item["pluginId"] as? String else { continue }
                        let name = (item["name"] as? String) ?? id
                        let version = (item["versionString"] as? String) ?? "unknown"
                        let host = (item["host"] as? String) ?? file.deletingPathExtension().lastPathComponent
                        let path = (item["path"] as? String) ?? ""
                        let key = "UXP|\(id)|\(host)|\(path)"
                        if seen.insert(key).inserted {
                            results.append(InstalledPlugin(id: id, name: name, version: version, type: "UXP", hosts: [host], path: path))
                        }
                    }
                }
            }

            if let extDirs = try? fm.contentsOfDirectory(at: externalDir, includingPropertiesForKeys: nil) {
                for dir in extDirs {
                    let manifestURL = dir.appendingPathComponent("manifest.json")
                    guard let meta = try? parseUXPManifest(at: manifestURL) else { continue }
                    let hosts = meta.hosts.map { mapHost($0.app).1 }
                    let alreadyListed = results.contains { $0.type == "UXP" && $0.id == meta.id }
                    if !alreadyListed {
                        results.append(InstalledPlugin(id: meta.id, name: meta.name, version: meta.version, type: "UXP", hosts: hosts, path: dir.path))
                    }
                }
            }

            let cepDir = root.appendingPathComponent("CEP/extensions", isDirectory: true)
            if let cepDirs = try? fm.contentsOfDirectory(at: cepDir, includingPropertiesForKeys: nil) {
                for dir in cepDirs {
                    let xmlURL = dir.appendingPathComponent("CSXS/manifest.xml")
                    guard let meta = try? parseCEPManifest(at: xmlURL) else { continue }
                    let key = "CEP|\(meta.id)|\(dir.path)"
                    if seen.insert(key).inserted {
                        results.append(InstalledPlugin(id: meta.id, name: meta.name, version: meta.version, type: "CEP", hosts: ["CEP"], path: dir.path))
                    }
                }
            }
        }

        return results.filter { plugin in
            guard let hostFilter else { return true }
            return plugin.hosts.contains { $0.lowercased() == hostFilter }
        }.sorted { $0.id.lowercased() < $1.id.lowercased() }
    }

    static func bridgeInstall(executablePath: String) throws -> String {
        let sourceURL = URL(fileURLWithPath: executablePath).standardizedFileURL
        guard fm.isExecutableFile(atPath: sourceURL.path) else {
            throw BridgeError("Executable not found: \(sourceURL.path)")
        }

        let appURL = URL(fileURLWithPath: upiaAppPath, isDirectory: true)
        let contentsURL = appURL.appendingPathComponent("Contents", isDirectory: true)
        let macOSURL = contentsURL.appendingPathComponent("MacOS", isDirectory: true)
        let destBinary = macOSURL.appendingPathComponent("UnifiedPluginInstallerAgent")
        let plistURL = contentsURL.appendingPathComponent("Info.plist")

        try fm.createDirectory(at: macOSURL, withIntermediateDirectories: true)

        if sourceURL.path != destBinary.path {
            let tmpBinary = macOSURL.appendingPathComponent("UnifiedPluginInstallerAgent.tmp.\(UUID().uuidString)")
            try fm.copyItem(at: sourceURL, to: tmpBinary)
            try fm.setAttributes([.posixPermissions: 0o755], ofItemAtPath: tmpBinary.path)
            _ = try fm.replaceItemAt(destBinary, withItemAt: tmpBinary)
        } else {
            try fm.setAttributes([.posixPermissions: 0o755], ofItemAtPath: destBinary.path)
        }

        let plist: [String: Any] = [
            "CFBundleIdentifier": upiaBundleID,
            "CFBundleExecutable": "UnifiedPluginInstallerAgent",
            "CFBundleName": "UnifiedPluginInstallerAgent",
            "CFBundleVersion": bridgeVersion,
            "CFBundleShortVersionString": bridgeVersion,
            "CFBundlePackageType": "APPL"
        ]
        let plistData = try PropertyListSerialization.data(fromPropertyList: plist, format: .xml, options: 0)
        try plistData.write(to: plistURL, options: .atomic)

        let systemRoot = Scope.system.adobeRoot
        try fm.createDirectory(at: systemRoot.appendingPathComponent("UXP/Plugins/External", isDirectory: true), withIntermediateDirectories: true)
        try fm.createDirectory(at: systemRoot.appendingPathComponent("UXP/PluginsInfo/v1", isDirectory: true), withIntermediateDirectories: true)

        let binDir = URL(fileURLWithPath: "/usr/local/bin", isDirectory: true)
        try fm.createDirectory(at: binDir, withIntermediateDirectories: true)
        if let _ = try? fm.attributesOfItem(atPath: localBinLink) {
            try fm.removeItem(atPath: localBinLink)
        }
        try fm.createSymbolicLink(atPath: localBinLink, withDestinationPath: destBinary.path)

        return "Installed UPIA bridge at \(appURL.path) and symlink \(localBinLink)"
    }

    static func bridgeUninstall() throws -> String {
        let appURL = URL(fileURLWithPath: upiaAppPath, isDirectory: true)
        let plistURL = appURL.appendingPathComponent("Contents/Info.plist")
        guard fm.fileExists(atPath: plistURL.path),
              let data = try? Data(contentsOf: plistURL),
              let plist = try? PropertyListSerialization.propertyList(from: data, format: nil) as? [String: Any],
              (plist["CFBundleIdentifier"] as? String) == upiaBundleID else {
            throw BridgeError("Refusing to uninstall: \(upiaAppPath) is not owned by Animation Bridge")
        }

        try fm.removeItem(at: appURL)
        if let dest = try? fm.destinationOfSymbolicLink(atPath: localBinLink),
           dest.hasPrefix(upiaAppPath) {
            try? fm.removeItem(atPath: localBinLink)
        }
        return "Uninstalled UPIA bridge from \(appURL.path)"
    }

    static func bridgeStatus() -> String {
        let appURL = URL(fileURLWithPath: upiaAppPath, isDirectory: true)
        let plistURL = appURL.appendingPathComponent("Contents/Info.plist")
        let binaryURL = appURL.appendingPathComponent("Contents/MacOS/UnifiedPluginInstallerAgent")

        var shimState = "not installed"
        if let data = try? Data(contentsOf: plistURL),
           let plist = try? PropertyListSerialization.propertyList(from: data, format: nil) as? [String: Any] {
            let bid = (plist["CFBundleIdentifier"] as? String) ?? "unknown"
            let ver = (plist["CFBundleShortVersionString"] as? String) ?? "unknown"
            let execOK = fm.isExecutableFile(atPath: binaryURL.path)
            shimState = bid == upiaBundleID
                ? "installed (v\(ver), executable: \(execOK))"
                : "foreign bundle present (\(bid))"
        }

        let linkTarget = (try? fm.destinationOfSymbolicLink(atPath: localBinLink)) ?? "missing"
        let plugins = list(filterHost: nil, scopeOverride: nil)
        let uxpCount = plugins.filter { $0.type == "UXP" }.count
        let cepCount = plugins.filter { $0.type == "CEP" }.count
        return "Bridge: \(shimState)\nSymlink: \(localBinLink) -> \(linkTarget)\nInstalled plugins: \(uxpCount) UXP, \(cepCount) CEP"
    }

    // MARK: - Private helpers

    private static func scopesToSearch(_ override: Scope?) -> [Scope] {
        if let override { return [override] }
        return [.user, .system]
    }

    private static func makeTempDir() throws -> URL {
        let dir = fm.temporaryDirectory.appendingPathComponent("animbridge-\(UUID().uuidString)", isDirectory: true)
        try fm.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir
    }

    private static func extractSafely(archive: URL, to staging: URL) throws {
        let listing = try runUnzip(["-Z1", archive.path])
        let entries = listing.split(whereSeparator: \.isNewline).map(String.init)
        guard !entries.isEmpty else {
            throw BridgeError("Archive is empty: \(archive.path)")
        }

        // Reject absolute paths, NUL bytes, and parent-directory traversal before unpacking.
        for entry in entries {
            if entry.hasPrefix("/") || entry.contains("\0") {
                throw BridgeError("Unsafe archive entry: \(entry)")
            }
            let components = entry.split(separator: "/")
            if components.contains("..") {
                throw BridgeError("Zip-slip path traversal rejected: \(entry)")
            }
        }

        _ = try runUnzip(["-qq", "-o", archive.path, "-d", staging.path])

        let stagingRoot = staging.standardizedFileURL.path
        let rootPrefix = stagingRoot.hasSuffix("/") ? stagingRoot : stagingRoot + "/"
        if let enumerator = fm.enumerator(at: staging, includingPropertiesForKeys: [.isSymbolicLinkKey]) {
            for case let itemURL as URL in enumerator {
                let values = try itemURL.resourceValues(forKeys: [.isSymbolicLinkKey])
                if values.isSymbolicLink == true {
                    let resolved = itemURL.resolvingSymlinksInPath().standardizedFileURL.path
                    guard resolved == stagingRoot || resolved.hasPrefix(rootPrefix) else {
                        throw BridgeError("Symlink escape rejected: \(itemURL.path) -> \(resolved)")
                    }
                }
            }
        }
    }

    private static func runUnzip(_ arguments: [String]) throws -> String {
        let proc = Process()
        proc.executableURL = URL(fileURLWithPath: "/usr/bin/unzip")
        proc.arguments = arguments
        let stdout = Pipe()
        let stderr = Pipe()
        proc.standardOutput = stdout
        proc.standardError = stderr
        try proc.run()
        let outData = stdout.fileHandleForReading.readDataToEndOfFile()
        let errData = stderr.fileHandleForReading.readDataToEndOfFile()
        proc.waitUntilExit()
        guard proc.terminationStatus == 0 else {
            let errText = String(data: errData, encoding: .utf8)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            throw BridgeError("unzip failed (\(proc.terminationStatus)): \(errText)")
        }
        return String(data: outData, encoding: .utf8) ?? ""
    }

    private static func parsePackage(in staging: URL) throws -> ParsedPackage {
        var candidates = [staging]
        let topItems = (try? fm.contentsOfDirectory(at: staging, includingPropertiesForKeys: [.isDirectoryKey])) ?? []
        let nonMacDirs = topItems.filter { url in
            url.lastPathComponent != "__MACOSX" &&
            ((try? url.resourceValues(forKeys: [.isDirectoryKey]).isDirectory) ?? false)
        }
        if nonMacDirs.count == 1 {
            candidates.append(nonMacDirs[0])
        }

        for dir in candidates {
            let uxpManifest = dir.appendingPathComponent("manifest.json")
            if fm.fileExists(atPath: uxpManifest.path) {
                let meta = try parseUXPManifest(at: uxpManifest)
                return .uxp(root: dir, id: meta.id, name: meta.name, version: meta.version, hosts: meta.hosts)
            }
            let cepManifest = dir.appendingPathComponent("CSXS/manifest.xml")
            if fm.fileExists(atPath: cepManifest.path) {
                let meta = try parseCEPManifest(at: cepManifest)
                return .cep(root: dir, id: meta.id, name: meta.name, version: meta.version)
            }
        }

        throw BridgeError("No UXP manifest.json or CEP CSXS/manifest.xml found in package")
    }

    private static func parseUXPManifest(at url: URL) throws -> (id: String, name: String, version: String, hosts: [HostSpec]) {
        let dict = try readJSONDict(at: url)
        guard let id = dict["id"] as? String, !id.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw BridgeError("UXP manifest.json missing required 'id'")
        }
        let name = (dict["name"] as? String).flatMap { $0.isEmpty ? nil : $0 } ?? id
        let version = (dict["version"] as? String).flatMap { $0.isEmpty ? nil : $0 } ?? "1.0.0"

        var hosts: [HostSpec] = []
        if let single = dict["host"] as? [String: Any] {
            if let app = single["app"] as? String, !app.isEmpty {
                let minV = (single["minVersion"] as? String) ?? "24.0.0"
                let maxV = single["maxVersion"] as? String
                hosts.append(HostSpec(app: app, minVersion: minV, maxVersion: maxV))
            }
        } else if let list = dict["host"] as? [[String: Any]] {
            for item in list {
                if let app = item["app"] as? String, !app.isEmpty {
                    let minV = (item["minVersion"] as? String) ?? "24.0.0"
                    let maxV = item["maxVersion"] as? String
                    hosts.append(HostSpec(app: app, minVersion: minV, maxVersion: maxV))
                }
            }
        }
        if hosts.isEmpty {
            hosts = [HostSpec(app: "premierepro", minVersion: "24.0.0", maxVersion: nil)]
        }
        return (id, name, version, hosts)
    }

    private static func parseCEPManifest(at url: URL) throws -> (id: String, name: String, version: String) {
        let doc = try XMLDocument(contentsOf: url, options: [])
        guard let root = doc.rootElement(),
              let id = root.attribute(forName: "ExtensionBundleId")?.stringValue,
              !id.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw BridgeError("CEP manifest.xml missing ExtensionBundleId")
        }
        let version = root.attribute(forName: "ExtensionBundleVersion")?.stringValue ?? "1.0.0"
        let name = root.attribute(forName: "ExtensionBundleName")?.stringValue ?? id
        return (id, name, version)
    }

    private static func mapHost(_ rawApp: String) -> (jsonFile: String, hostKey: String) {
        switch rawApp.lowercased() {
        case "premierepro", "ppro", "pr", "premiere":
            return ("premierepro.json", "premierepro")
        case "ps", "phsp", "photoshop":
            return ("PS.json", "PS")
        case "aeft", "ae", "aftereffects":
            return ("aftereffects.json", "aftereffects")
        case "id", "idsn", "indesign":
            return ("ID.json", "ID")
        case "ilst", "illustrator":
            return ("ILST.json", "ILST")
        case "xd":
            return ("XD.json", "XD")
        default:
            return ("\(rawApp.lowercased()).json", rawApp)
        }
    }

    private static func sanitizeSegment(_ raw: String) throws -> String {
        let allowed = CharacterSet(charactersIn: "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789._-")
        let cleaned = String(raw.unicodeScalars.map { allowed.contains($0) ? Character($0) : "_" })
        guard !cleaned.isEmpty, cleaned != ".", cleaned != ".." else {
            throw BridgeError("Invalid plugin identifier or version: \(raw)")
        }
        return cleaned
    }

    private static func removeExistingUXPFolders(idPrefix: String, in externalDir: URL) throws {
        guard let entries = try? fm.contentsOfDirectory(at: externalDir, includingPropertiesForKeys: nil) else { return }
        for entry in entries {
            let name = entry.lastPathComponent
            if name == idPrefix || name.hasPrefix("\(idPrefix)_") {
                try fm.removeItem(at: entry)
            }
        }
    }

    private static func applyReadablePermissions(at dir: URL) throws {
        try fm.setAttributes([.posixPermissions: 0o755], ofItemAtPath: dir.path)
        guard let enumerator = fm.enumerator(at: dir, includingPropertiesForKeys: [.isDirectoryKey, .isSymbolicLinkKey]) else { return }
        for case let item as URL in enumerator {
            let vals = try item.resourceValues(forKeys: [.isDirectoryKey, .isSymbolicLinkKey])
            if vals.isSymbolicLink == true { continue }
            if vals.isDirectory == true {
                try? fm.setAttributes([.posixPermissions: 0o755], ofItemAtPath: item.path)
            } else if let attrs = try? fm.attributesOfItem(atPath: item.path),
                      let perms = attrs[.posixPermissions] as? Int {
                let updated = (perms & 0o111) != 0 ? 0o755 : 0o644
                try? fm.setAttributes([.posixPermissions: updated], ofItemAtPath: item.path)
            }
        }
    }

    private static func readJSONDict(at url: URL) throws -> [String: Any] {
        let data = try Data(contentsOf: url)
        guard let obj = try JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            throw BridgeError("Expected JSON object in \(url.path)")
        }
        return obj
    }

    private static func upsertRegistry(at fileURL: URL, pluginId: String, entry: [String: Any]) throws {
        var plugins: [[String: Any]] = []
        if fm.fileExists(atPath: fileURL.path) {
            if let existing = try? readJSONDict(at: fileURL),
               let arr = existing["plugins"] as? [[String: Any]] {
                plugins = arr.filter { (($0["pluginId"] as? String)?.lowercased() ?? "") != pluginId.lowercased() }
            } else {
                let backup = fileURL.appendingPathExtension("bak.\(Int(Date().timeIntervalSince1970))")
                try? fm.copyItem(at: fileURL, to: backup)
                fputs("Warning: backed up corrupt registry \(fileURL.path) -> \(backup.path)\n", stderr)
            }
        }
        plugins.append(entry)
        try writeJSONAtomically(["plugins": plugins], to: fileURL)
    }

    private static func removeFromRegistry(at fileURL: URL, matching needle: String) throws -> [String] {
        guard fm.fileExists(atPath: fileURL.path),
              let existing = try? readJSONDict(at: fileURL),
              let arr = existing["plugins"] as? [[String: Any]] else {
            return []
        }

        var kept: [[String: Any]] = []
        var removedPaths: [String] = []
        for item in arr {
            let pid = (item["pluginId"] as? String)?.lowercased() ?? ""
            let name = (item["name"] as? String)?.lowercased() ?? ""
            if pid == needle || name == needle {
                if let p = item["path"] as? String {
                    removedPaths.append(p)
                }
            } else {
                kept.append(item)
            }
        }

        if !removedPaths.isEmpty {
            try writeJSONAtomically(["plugins": kept], to: fileURL)
        }
        return removedPaths
    }

    private static func externalFolderURL(fromRegistryPath rawPath: String, externalDir: URL) -> URL? {
        guard let range = rawPath.range(of: "/External/") else { return nil }
        let folder = String(rawPath[range.upperBound...])
        guard !folder.isEmpty, !folder.contains("/"), folder != ".", folder != ".." else { return nil }
        return externalDir.appendingPathComponent(folder, isDirectory: true)
    }

    private static func writeJSONAtomically(_ object: [String: Any], to url: URL) throws {
        let data = try JSONSerialization.data(withJSONObject: object, options: [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes])
        let tmp = url.deletingLastPathComponent().appendingPathComponent(".\(url.lastPathComponent).tmp.\(UUID().uuidString)")
        try data.write(to: tmp, options: .atomic)
        try fm.setAttributes([.posixPermissions: 0o644], ofItemAtPath: tmp.path)
        _ = try fm.replaceItemAt(url, withItemAt: tmp)
    }
}
