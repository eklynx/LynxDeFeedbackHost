---
title: Advanced settings
order: 11
summary: Settings you can read and change from Terminal with the defaults command.
---

Most settings can also be read and changed from Terminal, for example to set up a Mac you reach over SSH. They are stored
in the app's defaults domain, `com.eklynx.sound.DeFeedbackHost`.

```
defaults read   com.eklynx.sound.DeFeedbackHost Host.bufferSize
defaults write  com.eklynx.sound.DeFeedbackHost Host.autoRunOnStartup -bool true
defaults delete com.eklynx.sound.DeFeedbackHost Host.autoRunOnStartup
```

> Never run `defaults delete com.eklynx.sound.DeFeedbackHost` with no key: that erases **all** of the app's settings.

## Host settings

| Key | Type | Default | What it does |
|-----|------|---------|--------------|
| `Host.autoRunOnStartup` | yes/no | no | **Auto-run host on application startup**. |
| `Host.preventSleep` | yes/no | no | **Prevent sleep and screen saver**. |
| `Host.newInstancesStartMuted` | yes/no | no | **Start new instances muted**. |
| `Host.newInstancesStartBypassed` | yes/no | no | **Start new instances bypassed**. |
| `Host.parallelRendering` | yes/no | no | **Multi-core parallel rendering**. Held back while the host runs. |
| `Host.bufferSize` | number | app default | **Buffer** size. Must be a size the app offers; held back while the host runs. |
| `Host.shutdownEnabled` | yes/no | no | **Allow the shutdown command**. |
| `Host.shutdownTestMode` | yes/no | no | **Test mode (don't really shut down)**. |
| `Host.shutdownPhrase` | text | `shutdown now` | **Shutdown phrase**. |
| `Host.streamDeckAutoUpdate` | yes/no | yes | **Update the plugin automatically**. |

These take effect straight away in a running app.

## Update settings

Quit the app before changing these; they apply when it next starts.

| Key | Type | Default | What it does |
|-----|------|---------|--------------|
| `Updates.enabled` | yes/no | no | **Check for updates automatically**. |
| `Updates.checkInterval` | seconds | 86400 | **Check**: one of 3600, 21600, 86400 or 604800. |
| `Updates.channel` | text | `release` | **Channel**: `release`, `prerelease` or `nightly`. |

The complete list, including settings used for testing, is in the project's
[debug settings reference](https://github.com/eklynx/LynxDeFeedbackHost/blob/main/docs/debug-settings.md).
