//
//  SleepPreventionTests.swift
//  DeFeedbackHostTests
//
//  Covers docs/power-spec.md rules PW1 to PW7 (#75). The host tests use a counting fake; the IOKit
//  tests take and release real assertions, which is harmless and checked through IOPMCopyAssertionsByProcess.
//
import Foundation
import IOKit.pwr_mgt
import Testing

@testable import DeFeedbackHost

@MainActor
private final class FakeSleepPrevention: SleepPreventing {
    private(set) var calls: [Bool] = []
    func setActive(_ active: Bool) { calls.append(active) }
}

@MainActor
struct SleepPreventionTests {

    private func makeDefaults() -> (UserDefaults, () -> Void) {
        let name = "SleepPreventionTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: name)!
        defaults.removePersistentDomain(forName: name)
        return (defaults, { defaults.removePersistentDomain(forName: name) })
    }

    /// How many assertions with our reason this process currently holds.
    private func heldAssertions() -> Int {
        var byProcess: Unmanaged<CFDictionary>?
        guard IOPMCopyAssertionsByProcess(&byProcess) == kIOReturnSuccess,
              let all = byProcess?.takeRetainedValue() as? [Int: [[String: Any]]],
              let mine = all[Int(ProcessInfo.processInfo.processIdentifier)] else { return 0 }
        return mine.filter { ($0[kIOPMAssertionNameKey as String] as? String) == IOKitSleepPrevention.reason }.count
    }

    @Test("PW1: sleep prevention is off by default")
    func offByDefault() {
        #expect(AudioHost().preventSleep == false)
        #expect(HostSettings().preventSleep == false)
        #expect(HostPreferences().preventSleep == false)
    }

    @Test("PW2: turning the setting on or off tells the sleep prevention")
    func settingDrivesPrevention() {
        let host = AudioHost()
        let fake = FakeSleepPrevention()
        host.sleepPrevention = fake
        host.preventSleep = true
        host.preventSleep = false
        #expect(fake.calls == [true, false])
    }

    @Test("PW3: a stored setting is applied when the app state loads")
    func appliedAtLaunch() async {
        let (defaults, cleanup) = makeDefaults()
        defer { cleanup() }
        var settings = HostSettings()
        settings.preventSleep = true
        SettingsStore.save(settings, to: defaults)

        let host = AudioHost(defaults: defaults)
        let fake = FakeSleepPrevention()
        host.sleepPrevention = fake
        await host.loadApplicationState()
        #expect(host.preventSleep)
        #expect(fake.calls.last == true)
    }

    @Test("PW4: the real prevention holds two assertions, and holding twice adds none")
    func takesTwoAssertionsOnce() {
        let prevention = IOKitSleepPrevention()
        defer { prevention.setActive(false) }
        prevention.setActive(true)
        prevention.setActive(true)
        #expect(prevention.isHolding)
        #expect(heldAssertions() == 2)
    }

    @Test("PW5: turning it off releases everything, and off again is harmless")
    func releases() {
        let prevention = IOKitSleepPrevention()
        prevention.setActive(true)
        prevention.setActive(false)
        prevention.setActive(false)
        #expect(!prevention.isHolding)
        #expect(heldAssertions() == 0)
    }

    @Test("PW6: dropping the prevention releases its assertions")
    func releasedOnDeinit() {
        var prevention: IOKitSleepPrevention? = IOKitSleepPrevention()
        prevention?.setActive(true)
        prevention = nil
        #expect(heldAssertions() == 0)
    }

    @Test("PW7: the setting is the Host.preventSleep key, read from defaults and written back")
    func settingIsADefaultsKey() {
        let (defaults, cleanup) = makeDefaults()
        defer { cleanup() }
        #expect(HostPreferences.Key.preventSleep == "Host.preventSleep")
        defaults.set("YES", forKey: "Host.preventSleep")
        #expect(SettingsStore.load(from: defaults).preventSleep)
        defaults.set("banana", forKey: "Host.preventSleep")
        #expect(SettingsStore.load(from: defaults).preventSleep == false)
        var settings = HostSettings()
        settings.preventSleep = true
        SettingsStore.save(settings, to: defaults)
        #expect(defaults.bool(forKey: "Host.preventSleep"))
    }
}
