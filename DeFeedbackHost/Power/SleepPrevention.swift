//
//  SleepPrevention.swift
//  DeFeedbackHost
//
//  ┌─────────────────────────────────────────────────────────────────────────────────────────┐
//  │ AI AGENTS: this file is the SOURCE OF TRUTH for the `Power` namespace. Read the contract │
//  │ below before touching sleep or screen saver handling. Implementations live in sibling   │
//  │ files; the spec is docs/power-spec.md (GitHub #75), tests: SleepPreventionTests.swift.  │
//  └─────────────────────────────────────────────────────────────────────────────────────────┘
//
//  # Model
//
//  "Sleep prevention" is the app holding the Mac awake and the screen saver off while it runs. The user
//  controls it with the "Prevent sleep and screen saver" setting (`AudioHost.preventSleep`, stored as
//  `Host.preventSleep`, default off). The app applies it through `SleepPreventing`.
//
//  # `SleepPreventing` contract
//
//  - Happy path: `setActive(true)` stops idle system sleep, idle display sleep and therefore the screen
//    saver, until `setActive(false)` or the process ends. `setActive(false)` gives all of that back.
//  - Idempotent: `setActive(true)` twice is still one hold; `setActive(false)` when nothing is held does
//    nothing. Callers need not track state.
//  - Edge cases: it cannot stop a manual Sleep, closing the lid, or a low-battery sleep (macOS decides
//    those). If macOS refuses an assertion the failure is logged and the call returns normally: this
//    never throws and never stops the app. The holds belong to the process, so a crash releases them.
//  - Threading: call from the main actor.
//
import Foundation

@MainActor
protocol SleepPreventing: AnyObject {
    /// Starts or stops holding the Mac awake. See the contract above.
    func setActive(_ active: Bool)
}

/// Does nothing. The default for `AudioHost` and the one used under XCTest, so no test changes the
/// real power state of the machine running it.
@MainActor
final class InertSleepPrevention: SleepPreventing {
    func setActive(_ active: Bool) {}
}
