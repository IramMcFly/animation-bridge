import Foundation
import Darwin

@main
struct AnimationBridgeCLI {
    static func main() {
        let rawArgs = Array(CommandLine.arguments.dropFirst())
        logInvocation(args: rawArgs)

        do {
            let output = try dispatch(rawArgs, depth: 0)
            if !output.isEmpty {
                print(output)
            }
            exit(0)
        } catch let err as BridgeError {
            fputs("Error: \(err.message)\n", stderr)
            print("Failed: \(err.message), status = \(err.statusCode)")
            exit(1)
        } catch {
            fputs("Error: \(error.localizedDescription)\n", stderr)
            print("Failed: \(error.localizedDescription), status = -1")
            exit(1)
        }
    }

    private static func dispatch(_ rawArgs: [String], depth: Int) throws -> String {
        guard depth <= 2 else {
            throw BridgeError("Maximum --commands recursion depth exceeded")
        }

        var scopeOverride: Scope?
        var customRoot: String?
        var positional: [String] = []

        var i = 0
        while i < rawArgs.count {
            let arg = rawArgs[i]
            switch arg {
            case "--scope":
                guard i + 1 < rawArgs.count else { throw BridgeError("--scope requires user or system") }
                let val = rawArgs[i + 1].lowercased()
                if val == "user" {
                    scopeOverride = .user
                } else if val == "system" {
                    scopeOverride = .system
                } else {
                    throw BridgeError("Invalid --scope value: \(rawArgs[i + 1])")
                }
                i += 2
            case "--root":
                guard i + 1 < rawArgs.count else { throw BridgeError("--root requires a directory path") }
                customRoot = rawArgs[i + 1]
                i += 2
            default:
                positional.append(arg)
                i += 1
            }
        }

        if let customRoot {
            let prefix: String
            if case .system = scopeOverride {
                prefix = "$systemPlugins"
            } else {
                prefix = "$localPlugins"
            }
            scopeOverride = .custom(URL(fileURLWithPath: customRoot, isDirectory: true), prefix: prefix)
        }

        let effectiveScope = scopeOverride ?? Scope.defaultScope()
        guard let cmd = positional.first else {
            return helpText()
        }

        switch cmd.lowercased() {
        case "--install", "/install", "install":
            guard positional.count >= 2 else { throw BridgeError("\(cmd) requires a package path") }
            return try Installer.install(packagePath: positional[1], scope: effectiveScope)

        case "--remove", "/remove", "remove":
            guard positional.count >= 2 else { throw BridgeError("\(cmd) requires a plugin ID, name, or package path") }
            return try Installer.remove(target: positional[1], scopeOverride: scopeOverride)

        case "--list", "/list", "list":
            let hostFilter = positional.count >= 2 ? positional[1] : "all"
            let plugins = Installer.list(filterHost: hostFilter, scopeOverride: scopeOverride)
            if plugins.isEmpty {
                return "No plugins installed"
            }
            return plugins.map {
                "\($0.name) (id: \($0.id)), version \($0.version) [\($0.type): \($0.hosts.joined(separator: ","))]"
            }.joined(separator: "\n")

        case "--commands", "/commands":
            guard positional.count >= 2 else { throw BridgeError("\(cmd) requires a command string") }
            let innerArgs = tokenizeCommandLine(positional[1])
            let forwarded = (customRoot.map { ["--root", $0] } ?? []) + innerArgs
            return try dispatch(forwarded, depth: depth + 1)

        case "bridge":
            guard positional.count >= 2 else { throw BridgeError("bridge requires subcommand: install | uninstall | status") }
            switch positional[1].lowercased() {
            case "install":
                return try Installer.bridgeInstall(executablePath: CommandLine.arguments[0])
            case "uninstall":
                return try Installer.bridgeUninstall()
            case "status":
                return Installer.bridgeStatus()
            default:
                throw BridgeError("Unknown bridge subcommand: \(positional[1])")
            }

        case "--version", "/version", "version":
            return "Animation Bridge \(bridgeVersion)"

        case "--help", "-h", "/help", "help":
            return helpText()

        default:
            throw BridgeError("Unknown command: \(cmd). Run --help for usage.")
        }
    }

    private static func helpText() -> String {
        """
        Animation Bridge \(bridgeVersion) — Adobe UPIA shim and CCX/ZXP installer

        Usage:
          animation-bridge --install <package.ccx|package.zxp>
          animation-bridge --remove <pluginId|name|package>
          animation-bridge --list [all|<host>]
          animation-bridge --commands "<subcommand args>"
          animation-bridge bridge <install|uninstall|status>
          animation-bridge --version | --help

        Options:
          --scope <user|system>   Target user or system Adobe directory
          --root <dir>            Override Adobe Application Support directory
        """
    }

    private static func tokenizeCommandLine(_ input: String) -> [String] {
        var tokens: [String] = []
        var current = ""
        var quote: Character?
        var escaping = false

        for ch in input {
            if escaping {
                current.append(ch)
                escaping = false
                continue
            }
            if ch == "\\" && quote != "'" {
                escaping = true
                continue
            }
            if let q = quote {
                if ch == q {
                    quote = nil
                } else {
                    current.append(ch)
                }
                continue
            }
            if ch == "\"" || ch == "'" {
                quote = ch
            } else if ch.isWhitespace {
                if !current.isEmpty {
                    tokens.append(current)
                    current = ""
                }
            } else {
                current.append(ch)
            }
        }
        if !current.isEmpty {
            tokens.append(current)
        }
        return tokens
    }

    private static func logInvocation(args: [String]) {
        let fm = FileManager.default
        let line = "[\(ISO8601DateFormatter().string(from: Date()))] euid=\(geteuid()) args=\(args.joined(separator: " "))\n"
        guard let data = line.data(using: .utf8) else { return }

        let logDir = fm.homeDirectoryForCurrentUser.appendingPathComponent("Library/Logs/AnimationBridge", isDirectory: true)
        let primaryLog = logDir.appendingPathComponent("bridge.log")
        let fallbackLog = URL(fileURLWithPath: "/tmp/animation-bridge.log")

        let target: URL
        if (try? fm.createDirectory(at: logDir, withIntermediateDirectories: true)) != nil {
            target = primaryLog
        } else {
            target = fallbackLog
        }

        if fm.fileExists(atPath: target.path),
           let handle = try? FileHandle(forWritingTo: target) {
            defer { try? handle.close() }
            _ = try? handle.seekToEnd()
            try? handle.write(contentsOf: data)
        } else {
            try? data.write(to: target, options: .atomic)
        }
    }
}
