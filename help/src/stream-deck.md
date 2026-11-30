---
title: Stream Deck
order: 7
summary: Installing the Stream Deck plug-in, its actions, and what each key image means.
---

DeFeedback Host comes with an [Elgato Stream Deck](https://www.elgato.com/us/en/s/explore-stream-deck) plug-in. The
**web server must be on** ([Web Control](web-control.md)) for it to work.

## Installing

Open **Settings › StreamDeck** and press **Install/Update Stream Deck Plugin**. The Stream Deck app opens and installs the
plug-in. The button is dimmed, with a note under it, if the Stream Deck app or the plug-in can't be found.

The same page shows whether the installed plug-in is out of date, newer than the one in this app, or incompatible.

**Update the plugin automatically** (on by default): when the app starts and it finds an older plug-in installed, it
replaces it. This needs the Stream Deck app to be running and Elgato's `streamdeck` command line tool
(`npm install -g @elgato/cli`). If either is missing the app just warns you and you can use **Install/Update Stream Deck
Plugin** instead.

## Connection settings

These are shared by every action: change one and all of them change.

| Setting | What to enter |
|---------|---------------|
| hostname | `localhost` if the Stream Deck is plugged into the Mac running the host, otherwise that Mac's name or IP address. |
| port | The web server's port (8787 by default). |
| username, password | Only if **Require sign-in** is on. |

## The actions

Each action has an **InstanceName** setting: the name of the [instance](instances.md) it controls.

### Mute

Mutes or unmutes the instance.

| Image | State |
|-------|-------|
| ![Unmuted](images/unmuted.png) | Unmuted |
| ![Muted](images/muted.png) | Muted |

### Bypass

Passes the instance's input straight to its output.

| Image | State |
|-------|-------|
| ![Active](images/active.png) | Active (plug-in processing) |
| ![Bypassed](images/bypassed.png) | Bypassed |

### Strength

Sets the plug-in's **Strength** to the value you choose for the key (the **Strength** setting).

| Image | State |
|-------|-------|
| ![Strength set](images/strength-set.png) | The instance's strength matches this key's value |
| ![Strength unset](images/strength-unset.png) | It doesn't match |
| ![Strength, plug-in bypassed](images/strength-bypassed-plugin.png) | The plug-in is bypassed |
| ![Invalid strength](images/strength-invalid-value.png) | The value in this key's settings isn't valid |

On a Stream Deck with dials (such as the Stream Deck +) the Strength action is also a **dial**: turn it to change the
strength smoothly.

### Shutdown

Shuts the Mac down. It is protected on purpose: see [Shutdown](shutdown.md).

## When a key shows a problem

The key image changes to show what's wrong.

- **Can't contact the host.** Check that the app is running, the web server is on and reachable, and the hostname, port
  and sign-in match.

  ![Muted, disconnected](images/muted-disconnected.png) ![Bypass, disconnected](images/bypass-disconnected.png)
  ![Strength set, disconnected](images/strength-set-disconnected.png) ![Strength unset, disconnected](images/strength-unset-disconnected.png)

- **The host is stopped.** Press **Run** in the app ([The main window](main-window.md)).

  ![Bypass, stopped](images/bypass-stopped.png) ![Mute, stopped](images/muted-stopped.png)
  ![Strength, stopped](images/strength-stopped-active.png)

- **Invalid instance name.** The key's **InstanceName** doesn't match any instance. Names must match exactly; renaming an
  instance breaks keys that used the old name.

  ![Strength, invalid instance](images/strength-invalid-instance.png) ![Unmuted, invalid instance](images/unmuted-invalid-instance.png)
  ![Bypass, invalid instance](images/bypass-invalid-instance.png)
