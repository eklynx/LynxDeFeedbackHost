---
title: Updates
order: 9
summary: Update channels, checking for updates, installing, and reinstalling the newest build of a channel.
---

Updates are in **Settings › General › Updates**. Nothing is ever downloaded or installed until **you** choose to.
Updates are delivered with [Sparkle](https://sparkle-project.org).

## Checking

- **Check for updates automatically**: off by default. When on, the app checks at launch and then on the schedule below.
- **Check**: how often: every hour, 6 hours, day or week.
- **Check Now**: checks immediately. You can also use **Check for Updates…** in the app menu.

When a newer version exists, the app says so in the main window, in Settings and on the web page, with a link to that
release's notes on GitHub (**Release notes**). The web page only reports it; installing is done in the app.

## Installing

Press **Update Now** (or **Update Now…** in the app menu). Sparkle downloads the update, verifies it and installs it.

## Channels

The **Channel** picker chooses which builds you are offered.

| Channel | You get | For |
|---------|---------|-----|
| **Release** (default) | Fully tested versions. | Everyday use, live shows. |
| **Pre-release** | Releases plus beta builds with new features and fixes that aren't fully tested. | Trying what's coming. |
| **Nightly** | Everything, including a build most nights when the code changed. Only the newest seven are kept. | Testing work in progress. Not for live use. |

Changing the channel clears the update the app knew about and checks again right away.

## Reinstall Latest

**Reinstall Latest** installs the newest build **on the chosen channel**, even if it is older than what you have now or
the same. It works even when automatic checking is off.

Use it to:

- move from a nightly back to the latest pre-release or release after you change the channel (the app would otherwise say
  you're up to date, because nightly builds are numbered by date and are "newer"),
- repair an install.

## Version numbers

- Version numbers: a nightly looks like `0.3.0-20261129182356.5ccacde` (version, build time, short code hash). See the
  [Glossary](glossary.md).
