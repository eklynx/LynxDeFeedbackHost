//
//  AutomationPermission.swift
//  DeFeedbackHost
//
//  Automation (System Events) checker. Contract: PermissionChecking.swift. Only matters while a
//  real shutdown is possible, so (spec SH5) it reports `.granted` unless shutdown is enabled AND
//  test mode is off; only then does it look at, or ask for, the real permission.
//
import AppKit
import Foundation

/// Seam over the system's Automation permission query so tests don't touch it.
@MainActor
protocol AutomationAuthorizing: AnyObject {
    /// State of the permission to send Apple events to System Events. Prompts only if `askUser`.
    func state(askUser: Bool) -> PermissionState

    /// Launches System Events if needed and waits (up to a few seconds, without blocking the main thread)
    /// until it is running. The permission query, and so the consent prompt, only works once it is.
    func ensureTargetRunning() async

    /// Human-readable lines for the log: how macOS answers for specific Apple events as well as the
    /// wildcard query `state` uses. Never prompts and never changes any state. Informational only
    /// (spec SH28); empty by default.
    func diagnostics() -> [String]
}

extension AutomationAuthorizing {
    func ensureTargetRunning() async {}
    func diagnostics() -> [String] { [] }
}

@MainActor
final class SystemAutomationAuthorizer: AutomationAuthorizing {

    static let targetBundleID = "com.apple.systemevents"

    private var isTargetRunning: Bool {
        !NSRunningApplication.runningApplications(withBundleIdentifier: Self.targetBundleID).isEmpty
    }

    /// Starts System Events hidden if it isn't running; returns immediately.
    private func launchTargetIfNeeded() {
        guard !isTargetRunning,
              let url = NSWorkspace.shared.urlForApplication(withBundleIdentifier: Self.targetBundleID) else { return }
        let configuration = NSWorkspace.OpenConfiguration()
        configuration.activates = false
        configuration.addsToRecentItems = false
        configuration.hides = true
        NSWorkspace.shared.openApplication(at: url, configuration: configuration)
    }

    func ensureTargetRunning() async {
        launchTargetIfNeeded()
        for _ in 0..<50 where !isTargetRunning { try? await Task.sleep(for: .milliseconds(100)) }
    }

    /// Asks macOS (never prompting) about Apple events of `eventClass`/`eventID` to System Events.
    private func status(eventClass: AEEventClass, eventID: AEEventID) -> OSStatus {
        let target = NSAppleEventDescriptor(bundleIdentifier: Self.targetBundleID)
        guard let address = target.aeDesc else { return OSStatus(paramErr) }
        return AEDeterminePermissionToAutomateTarget(address, eventClass, eventID, false)
    }

    private static func name(of status: OSStatus) -> String {
        switch Int(status) {
        case Int(noErr): "noErr (allowed)"
        case -1743: "errAEEventNotPermitted (denied)"
        case -1744: "errAEEventWouldRequireUserConsent (not asked yet)"
        case -600: "procNotFound (System Events not running)"
        default: "other"
        }
    }

    private static func fourCharacters(_ code: FourCharCode) -> String {
        if code == FourCharCode(typeWildCard) { return "****" }
        let bytes = [24, 16, 8, 0].map { UInt8((code >> $0) & 0xFF) }
        return String(bytes: bytes, encoding: .macOSRoman) ?? String(code)
    }

    func diagnostics() -> [String] {
        launchTargetIfNeeded()
        let core = AEEventClass(kCoreEventClass)
        let wildcard = AEEventClass(typeWildCard)
        // The first line is what `state` asks; the rest are the specific events a shutdown may send,
        // plus a control event that any granted app can send.
        let queries: [(AEEventClass, AEEventID)] = [
            (wildcard, AEEventID(typeWildCard)),
            (core, AEEventID(kAEShutDown)),
            (core, AEEventID(kAEShowShutdownDialog)),
            (core, AEEventID(kAEQuitApplication)),
            (wildcard, AEEventID(kAEShutDown))
        ]
        var lines = queries.map { query -> String in
            let result = status(eventClass: query.0, eventID: query.1)
            return "\(Self.fourCharacters(query.0))/\(Self.fourCharacters(query.1)): \(result) \(Self.name(of: result))"
        }
        lines.append("macOS \(ProcessInfo.processInfo.operatingSystemVersionString), app at \(Bundle.main.bundlePath)")
        return lines
    }

    func state(askUser: Bool) -> PermissionState {
        // System Events is launched on demand; the permission query needs it running.
        launchTargetIfNeeded()
        let target = NSAppleEventDescriptor(bundleIdentifier: Self.targetBundleID)
        guard let address = target.aeDesc else { return .unknown }
        let status = AEDeterminePermissionToAutomateTarget(address, AEEventClass(typeWildCard),
                                                           AEEventID(typeWildCard), askUser)
        switch Int(status) {
        case Int(noErr): return .granted
        case -1743: return .denied                  // errAEEventNotPermitted
        case -1744: return .notDetermined           // errAEEventWouldRequireUserConsent
        default: return .unknown                    // e.g. -600 System Events not running yet
        }
    }
}

@MainActor
final class AutomationPermission: PermissionChecker {

    let permission = Permission.automation
    private let settings: ShutdownSettings
    private let authorizer: AutomationAuthorizing

    init(settings: ShutdownSettings, authorizer: AutomationAuthorizing? = nil) {
        self.settings = settings
        self.authorizer = authorizer ?? SystemAutomationAuthorizer()
    }

    /// Whether a real shutdown could be requested right now (SH5).
    private var isNeeded: Bool { settings.isEnabled && !settings.isTestMode }

    func check() async -> PermissionState {
        isNeeded ? authorizer.state(askUser: false) : .granted
    }

    /// Prompts only when the permission is needed, so a user who never enables shutdown never sees it.
    func request() async -> PermissionState {
        isNeeded ? authorizer.state(askUser: true) : .granted
    }
}
