# Sleep prevention: spec

Source of truth in code: `DeFeedbackHost/Power/SleepPrevention.swift` (contract), `IOKitSleepPrevention.swift`
(real implementation). Origin: GitHub issue #75. Tests: `DeFeedbackHostTests/SleepPreventionTests.swift`.

## Model

Settings › General › Application State has a **Prevent sleep and screen saver** toggle (`AudioHost.preventSleep`, key
`Host.preventSleep`, default off). While it is on and the app is running, the Mac does not idle-sleep, its display does
not sleep from idleness, and the screen saver does not start. It does not depend on the audio host being started.
It cannot stop a manual Sleep, closing the lid, or a low-battery sleep; the settings footer says so.

The app takes two IOKit power assertions (`PreventUserIdleSystemSleep`, `PreventUserIdleDisplaySleep`), named
"DeFeedback Host is keeping the Mac awake" in `pmset -g assertions`. They belong to the process, so a crash or quit
releases them.

## Rules

| Id | Rule | Test |
|----|------|------|
| PW1 | Off by default (app, saved settings, preferences). | `offByDefault` |
| PW2 | Turning the setting on or off tells the sleep prevention; no other path is needed. | `settingDrivesPrevention` |
| PW3 | A stored "on" is applied when the app state loads at launch. | `appliedAtLaunch` |
| PW4 | The real prevention holds two assertions; holding twice adds none. | `takesTwoAssertionsOnce` |
| PW5 | Turning it off releases all assertions; off when nothing is held does nothing. | `releases` |
| PW6 | Dropping the prevention releases its assertions. | `releasedOnDeinit` |
| PW7 | The setting is the `Host.preventSleep` defaults key (bool forms as for the other host keys; invalid reads as off). | `settingIsADefaultsKey` |
| PW8 | A refused assertion is logged and never stops the app (no throwing API). Not unit-testable: macOS does not refuse in practice. | n/a |
| PW9 | Unit tests never change the machine's power state: the app delegate installs the real prevention only outside XCTest. | n/a |
