//
//  IOKitSleepPrevention.swift
//  DeFeedbackHost
//
//  The real `SleepPreventing` (contract: SleepPrevention.swift, spec: docs/power-spec.md). It takes two
//  IOKit power assertions: one against idle system sleep, one against idle display sleep, which is also
//  what keeps the screen saver from starting. They show up in `pmset -g assertions`.
//
import Foundation
import IOKit.pwr_mgt
import os

@MainActor
final class IOKitSleepPrevention: SleepPreventing {

    /// What `pmset -g assertions` shows next to the app's name.
    static let reason = "DeFeedback Host is keeping the Mac awake"

    private static let types = [kIOPMAssertPreventUserIdleSystemSleep, kIOPMAssertPreventUserIdleDisplaySleep]

    private var assertionIDs: [IOPMAssertionID] = []

    var isHolding: Bool { !assertionIDs.isEmpty }

    func setActive(_ active: Bool) {
        if active {
            guard !isHolding else { return }
            take()
        } else {
            release()
        }
    }

    deinit {
        // `release()` is main-actor isolated; the IDs are plain values, so release them directly.
        for id in assertionIDs { IOPMAssertionRelease(id) }
    }

    private func take() {
        var taken: [IOPMAssertionID] = []
        for type in Self.types {
            var id = IOPMAssertionID(0)
            let result = IOPMAssertionCreateWithName(type as CFString,
                                                     IOPMAssertionLevel(kIOPMAssertionLevelOn),
                                                     Self.reason as CFString,
                                                     &id)
            if result == kIOReturnSuccess {
                taken.append(id)
            } else {
                Logger.host_application.error("Could not prevent sleep (\(type as String, privacy: .public)): IOReturn \(result)")
            }
        }
        assertionIDs = taken
        Logger.host_application.notice("Sleep prevention on (\(taken.count) of \(Self.types.count) assertions)")
    }

    private func release() {
        guard isHolding else { return }
        for id in assertionIDs { IOPMAssertionRelease(id) }
        assertionIDs = []
        Logger.host_application.notice("Sleep prevention off")
    }
}
