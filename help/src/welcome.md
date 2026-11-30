---
title: Welcome
order: 1
summary: What DeFeedback Host is for and what you need before you start.
---

## What it does

[Alpha Labs](https://www.alphalabsaudio.com/) makes the De-Feedback plug-in, which fights feedback on vocals in live
sound. DeFeedback Host is a small, fast host whose only job is to run that plug-in on a Mac, so the Mac can sit in an
audio rig with no screen or keyboard and still be controlled.

You can control it three ways:

- **The app window** on the Mac itself ([The main window](main-window.md), [Instances](instances.md)).
- **A web page** served by the app, for any device on your network ([Web Control](web-control.md)).
- **An Elgato Stream Deck**, for mute, bypass and strength at the press of a key or turn of a dial
  ([Stream Deck](stream-deck.md)).

## What you need

- **macOS 27 or newer.** The app relies on a macOS 27 audio feature that gives safe access to the plug-in's audio unit.
- **The Alpha Labs De-Feedback Audio Unit, installed, with your own licence.** DeFeedback Host does *not* contain the
  de-feedback processing; without the plug-in it shows "No Instances" and a message that the plug-in is not installed.
- **An audio interface** (or the Mac's built-in input and output) for the plug-in to process.
- Optional: an Elgato Stream Deck and the Stream Deck app.

## Good to know

- The app keeps **one copy** of itself running.
- The app remembers its settings between launches.
- Use at your own risk: this is a free, independent tool provided as-is.

Next: [First run and permissions](first-run.md).
