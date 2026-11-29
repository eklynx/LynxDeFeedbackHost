//
//  SparkleUpdateEngine.swift
//  DeFeedbackHost
//
//  The ONLY file that imports Sparkle. Implements `UpdateEngine` (see UpdateChecking.swift).
//
//  Sparkle is configured never to act on its own (Info.plist: SUEnableAutomaticChecks=NO,
//  SUAutomaticallyUpdate=NO). Background probes use `checkForUpdateInformation()`, which reports
//  through the delegate without UI. Only `presentUpdate()` shows Sparkle's flow.
//
import AppKit
import Foundation
import Sparkle

@MainActor
final class SparkleUpdateEngine: NSObject, UpdateEngine {

    private var controller: SPUStandardUpdaterController?
    private var configurationError: String?
    private var pending: [@MainActor (ProbeResult) -> Void] = []
    private var foundVersion: String?
    private var foundLink: URL?
    /// Read by `allowedChannels(for:)`; set at the start of every probe or user-facing check.
    private var channel: UpdateChannel = .default
    /// True only during a "Reinstall Latest" session (ReinstallPolicy.swift). Set by `presentReinstall`,
    /// cleared by every other entry point and when a cycle finishes, so a probe never sees it.
    private var forceReinstall = false
    private let willRelaunch: @MainActor () -> Void

    /// - Parameter willRelaunch: called just before Sparkle quits to install and relaunch, so the
    ///   caller can release the single-instance lock for the new process.
    init(willRelaunch: @escaping @MainActor () -> Void) {
        self.willRelaunch = willRelaunch
        super.init()
    }

    /// Sparkle is created on first use, not at launch: a second launch that bows out to the running
    /// copy, or a user who never enables updates, never starts it.
    private func prepare() {
        guard controller == nil, configurationError == nil else { return }

        // A build without a signing key can never verify an update. Say so instead of letting
        // Sparkle raise its own "contact the developer" alert.
        let key = Bundle.main.object(forInfoDictionaryKey: "SUPublicEDKey") as? String ?? ""
        guard !key.trimmingCharacters(in: .whitespaces).isEmpty else {
            configurationError = "Updates aren't configured in this build (no signing key)."
            return
        }

        let controller = SPUStandardUpdaterController(startingUpdater: false,
                                                      updaterDelegate: self,
                                                      userDriverDelegate: nil)
        do {
            try controller.updater.start()
            self.controller = controller
        } catch {
            configurationError = "Couldn't start the updater: \(error.localizedDescription)"
        }
    }

    func probe(channel: UpdateChannel, onResult: @escaping @MainActor (ProbeResult) -> Void) {
        self.channel = channel
        forceReinstall = false
        prepare()
        if let configurationError {
            onResult(.failed(configurationError))
            return
        }
        guard let updater = controller?.updater else {
            onResult(.failed("The updater isn't running."))
            return
        }
        // Coalesce: a probe or a user-facing session is already in flight.
        pending.append(onResult)
        guard pending.count == 1 else { return }
        guard updater.canCheckForUpdates else {
            finish(.failed("An update check is already in progress."))
            return
        }
        foundVersion = nil
        foundLink = nil
        updater.checkForUpdateInformation()
    }

    func presentUpdate(channel: UpdateChannel) {
        present(channel: channel, forcing: false)
    }

    func presentReinstall(channel: UpdateChannel) {
        present(channel: channel, forcing: true)
    }

    private func present(channel: UpdateChannel, forcing: Bool) {
        self.channel = channel
        forceReinstall = forcing
        prepare()
        guard let controller else {
            // No Sparkle: the best we can do is send the user to the releases page.
            forceReinstall = false
            NSWorkspace.shared.open(UpdateLinks.releasesPage)
            return
        }
        controller.checkForUpdates(nil)
    }

    private func finish(_ result: ProbeResult) {
        let callbacks = pending
        pending = []
        callbacks.forEach { $0(result) }
    }
}

// MARK: - SPUUpdaterDelegate

extension SparkleUpdateEngine: SPUUpdaterDelegate {

    /// A reinstall picks the newest item the channel allows; otherwise Sparkle's own choice (nil).
    nonisolated func bestValidUpdate(in appcast: SUAppcast, for updater: SPUUpdater) -> SUAppcastItem? {
        guard MainActor.assumeIsolated({ self.forceReinstall }) else { return nil }
        let items = appcast.items
        return ReinstallPolicy.newestIndex(of: items.map(\.date)).map { items[$0] }
    }

    /// Standard ordering, except during a reinstall, where the installed version counts as older than
    /// any item so the item picked above is accepted as an update (ReinstallPolicy.compare).
    nonisolated func versionComparator(for updater: SPUUpdater) -> (any SUVersionComparison)? {
        ReinstallComparator(host: Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "",
                            forcing: { MainActor.assumeIsolated { self.forceReinstall } })
    }

    nonisolated func updater(_ updater: SPUUpdater, didFindValidUpdate item: SUAppcastItem) {
        let version = item.displayVersionString
        let link = item.infoURL ?? item.releaseNotesURL
        // Sparkle calls its delegate on the main thread; assuming that keeps events in order.
        MainActor.assumeIsolated {
            self.foundVersion = version
            self.foundLink = link
        }
    }

    /// Channel filter: untagged (release) items always pass; tagged ones only if the user's channel
    /// includes them.
    nonisolated func allowedChannels(for updater: SPUUpdater) -> Set<String> {
        MainActor.assumeIsolated { self.channel.sparkleChannels }
    }

    nonisolated func updater(_ updater: SPUUpdater,
                             didFinishUpdateCycleFor updateCheck: SPUUpdateCheck,
                             error: (any Error)?) {
        MainActor.assumeIsolated { self.forceReinstall = false }
        // Only silent probes report here with `.updateInformation`; user-initiated sessions are
        // Sparkle's to present and need no result from us.
        guard updateCheck == .updateInformation else { return }
        let nsError = error as NSError?
        let isNoUpdate = nsError?.domain == SUSparkleErrorDomain
            && nsError?.code == Int(SUError.noUpdateError.rawValue)
        let message = error?.localizedDescription
        MainActor.assumeIsolated {
            if let version = self.foundVersion {
                self.finish(.updateAvailable(version: version, link: self.foundLink))
            } else if error == nil || isNoUpdate {
                self.finish(.upToDate)
            } else {
                self.finish(.failed(message ?? "Unknown error"))
            }
        }
    }

    nonisolated func updaterWillRelaunchApplication(_ updater: SPUUpdater) {
        // Synchronous on purpose: the app is about to quit, a Task might never run.
        MainActor.assumeIsolated { self.willRelaunch() }
    }
}

/// Adapts `ReinstallPolicy.compare` to Sparkle's comparison protocol.
private final class ReinstallComparator: NSObject, SUVersionComparison {
    private let host: String
    private let forcing: () -> Bool

    init(host: String, forcing: @escaping () -> Bool) {
        self.host = host
        self.forcing = forcing
    }

    func compareVersion(_ versionA: String, toVersion versionB: String) -> ComparisonResult {
        ReinstallPolicy.compare(versionA, to: versionB, host: host, forcing: forcing()) {
            SUStandardVersionComparator.default.compareVersion($0, toVersion: $1)
        }
    }
}
