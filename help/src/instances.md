---
title: Instances
order: 4
summary: Adding and removing plug-in instances, naming them, choosing channels, mute and bypass.
---

An **instance** is one copy of the De-Feedback plug-in processing one input channel to one output channel. Run one per
microphone.

## Adding and removing

Use the **+** and **−** buttons to add or remove an instance. You can do this at any time, even while the host is
running. Removing asks you to confirm ("Settings will not be saved"): the instance's settings are not kept.

With more than one instance, the chooser shows "Instance N of M" with skip buttons and numbered dots to move between them.
With none, the window says **No Instances: press + to add a new plug-in instance**.

## What each instance has

- **Name**: used by the web page and the Stream Deck to find the instance. Names must be unique and have a length limit.
  Rename one and any Stream Deck key using the old name shows "invalid instance" until you update it
  ([Stream Deck](stream-deck.md)).
- **Input channel** and **Output channel**: which device channel the instance reads and writes. You can change them live.
- **Mute**: silences the instance's output.
- **Bypass**: passes the input straight to the output, skipping the plug-in.
- The plug-in's own controls, shown inside the window.

## Defaults for new instances

In **Settings › General › New Instances**, turn on **Start new instances muted** and **Start new instances bypassed** so
that anything you add begins safe, with nothing live until you say so. See [Settings: General](settings-general.md).

## "Stereo buses"

Each instance reads **one** input channel and writes **one** output channel. If you see **Stereo buses** beside Mute
and Bypass, the plug-in would not accept a mono signal, so the app feeds it the same sound on both of its channels.
That is normal; it does not change which device channels you choose. For a stereo source, use two instances, one per side.
