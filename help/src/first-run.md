---
title: First run and permissions
order: 2
summary: The four permissions DeFeedback Host uses, why, and where to grant them.
---

When the app starts it asks macOS for what it needs, so the prompts come up at the start and not in the middle of a
show. Anything that is not allowed shows a warning in the main window, in **Settings › General › Permissions**, and on
the web page. The warning goes away by itself once you allow it.

| Permission | Why the app needs it | Where to grant it |
|------------|----------------------|-------------------|
| **Microphone** | To route the audio input through the plug-ins. | System Settings › Privacy & Security › Microphone |
| **Local Network** | So other devices can reach the web control page. | System Settings › Privacy & Security › Local Network |
| **Login Items** | So the app can launch at login and restart after a crash. Only needed when **Launch at login** or **Restart after a crash** is on. | System Settings › General › Login Items & Extensions |
| **Automation (System Events)** | Only for the [shutdown command](shutdown.md). Only asked for while the shutdown command is allowed. | System Settings › Privacy & Security › Automation |

Each warning has an **Open System Settings** button that takes you to the right page.

## If you said No

macOS asks only **once** per permission. If you denied one, the app can't ask again. Open the System Settings page in the
table above and switch it on for DeFeedbackHost. When you return to the app it notices and clears the warning.

## What happens without each one

- No **Microphone**: the input can't be routed through the plug-ins.
- No **Local Network**: the web page and the Stream Deck can't reach the app from other devices.
- No **Login Items** approval: launch at login and restart after a crash won't work.
- No **Automation**: the shutdown command can't shut the Mac down. Turn on test mode to check everything else first.

See also [Troubleshooting](troubleshooting.md).
