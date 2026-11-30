---
title: Troubleshooting
order: 11
summary: Every warning and banner the app shows, what it means and how to fix it.
---

## Warnings in the app

Warnings show in the main window, in **Settings › General** and on the web page, and clear on their own once fixed.

| Message | What it means | What to do |
|---------|---------------|------------|
| Microphone access is off, so DeFeedbackHost can't route audio input through the plug-ins. | macOS Microphone permission isn't granted. | **Open System Settings** › Privacy & Security › Microphone, turn on DeFeedbackHost. |
| Local Network access is off, so other devices can't reach the web control page. | Local Network permission isn't granted. | System Settings › Privacy & Security › Local Network. |
| Launch permissions need approval, so launch at login and restart after a crash won't work. | A Login Items approval is pending. | System Settings › General › Login Items & Extensions, allow DeFeedbackHost. |
| Automation access for System Events is off, so the shutdown command can't shut this Mac down. | Shutdown is allowed, test mode is off, and Automation isn't granted. | System Settings › Privacy & Security › Automation, or turn on test mode. |
| This copy was started outside the system's launch service, so a crash won't restart it yet. | The app wasn't started by macOS's launch service. | Press **Relaunch Now**. |
| Test mode is on: shutdown commands are accepted but the Mac stays up. | Information, not an error. | Turn test mode off in Settings › General › Shutdown when you're ready. |
| The phrase can't be empty. The last saved phrase is still in use. | You cleared the shutdown phrase. | Type a phrase. |
| Version X is available. | An update exists. | See [Updates](updates.md). |

If you denied a permission earlier, macOS won't ask again; use the System Settings link. See
[First run and permissions](first-run.md).

## Audio

**The host won't run.** The input and output devices must use the same sample rate. Set both pickers to the same rate
([The main window](main-window.md)).

**Can't change a device, rate or buffer size.** They are locked while the host is running. Press **Stop** first.

**Crackling, dropouts or a high DSP load.** Raise the **Buffer** size, turn on **Multi-core parallel rendering**, or use
fewer instances. Close other heavy programs on the Mac.

**"Channel N isn't available on the currently selected device".** The instance's channel doesn't exist on the device you
picked. Choose a different channel or device ([Instances](instances.md)).

**"No Instances" and a message that the plug-in isn't installed.** Install the Alpha Labs De-Feedback Audio Unit
([Welcome](welcome.md)).

## The web page

**It won't load.** Check that **Enable web server** is on, you used the **Address** from Settings › Web Control, and
**Local Network** is allowed. Both devices must be on the same network.

**It asks me to sign in.** **Require sign-in** is on: use the username and password from Settings › Web Control.

## Stream Deck

Key images that show a problem are explained in [Stream Deck](stream-deck.md): can't contact the host, host stopped, and
invalid instance name.

**The plug-in is out of date and won't update by itself.** The automatic update needs the Stream Deck app running and
Elgato's `streamdeck` tool. Use **Install/Update Stream Deck Plugin** in Settings › StreamDeck.

## Shutdown

**The Mac didn't shut down.** Is **Test mode** on? Is the **Automation** permission allowed? Did you type the phrase
exactly, with the right capitals? See [Shutdown](shutdown.md).

## Updates

**It says I'm up to date after I changed channel.** Use **Reinstall Latest** ([Updates](updates.md)).

## Still stuck?

Report it at [github.com/eklynx/LynxDeFeedbackHost/issues](https://github.com/eklynx/LynxDeFeedbackHost/issues). Say what
you did, what you expected and what happened, and your macOS and app versions (**About DeFeedback Host**).
