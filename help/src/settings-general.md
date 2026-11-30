---
title: "Settings: General"
order: 5
summary: Launch at login, restart after a crash, keeping the Mac awake, defaults for new instances.
---

Open **Settings** from the app menu (**Settings…**, ⌘,). The window has three tabs: **General**, **Web Control** and
**StreamDeck**. This page covers General. The shutdown and update sections of General have their own pages:
[Shutdown](shutdown.md) and [Updates](updates.md).

## App Auto-Launch

For a Mac that runs without anyone at it.

- **Launch at login**: starts DeFeedback Host when you log in to the Mac.
- **Restart after a crash**: if the app stops unexpectedly, macOS starts it again.

Things to know:

- Both need approval under **Login Items** ([First run and permissions](first-run.md)). If approval is pending, a
  warning with **Open System Settings** appears.
- If the app was started some other way (for example straight from Xcode or the Finder before the setting was on), a
  crash won't restart that copy yet. A warning with **Relaunch Now** fixes that.
- Quitting the app yourself, logging out and shutting down never trigger a restart.
- If you **move the app** to another folder, turn both settings off and on again so macOS follows the new location.

## Permissions

A list of every permission with its state and an **Open System Settings** button. See
[First run and permissions](first-run.md).

## Application State

- **Auto-run host on application startup**: start processing audio as soon as the app opens, with the devices and
  settings you last used. Without this, you press **Run** yourself.
- **Prevent sleep and screen saver**: while the app is running, the Mac won't go to sleep from being idle and the screen
  saver won't start. It applies from the moment the app opens, whether or not the host is running.

> **What it can't stop:** a manual **Sleep**, closing the lid of a laptop, or a very low battery. macOS decides those, not
> the app.

## New Instances

- **Start new instances muted**
- **Start new instances bypassed**

New instances you add begin muted and/or bypassed. See [Instances](instances.md).

## Shutdown and Updates

Further down the General tab: [Shutdown](shutdown.md) and [Updates](updates.md).
