---
title: The main window
order: 3
summary: Choosing audio devices, sample rate and buffer size, and starting and stopping the host.
---

The bar across the top of the main window sets up the audio. Below it are your [instances](instances.md).

## Devices and rates

- **Input** and **Output** pickers choose the audio devices. Each shows how many channels the device has. Choose
  **None** for no device in that direction.
- A **sample rate** picker for each direction sets the rate. A readout shows the rate in use.
- **Buffer** sets the buffer size. A small buffer means less delay but a harder-working Mac; a large one is safer but
  slower.
- **Multi-core parallel rendering** lets several instances process on different CPU cores. It helps when you run many
  instances.

> **The input and output must run at the same sample rate.** If they differ, the host can't run until you make them match.

## Run and Stop

Press **Run** to start processing audio and **Stop** to stop. While the host is running the devices, sample rates,
buffer size and parallel rendering are **locked**; stop the host to change them. Instances, and their channels, can be
changed at any time, even while running.

To have the host start by itself when the app opens, turn on **Auto-run host on application startup**
([Settings: General](settings-general.md)).

## DSP load

The **load** readout shows how busy the processor is with audio. Hover it for details. If it stays high, raise the buffer
size, turn on **Multi-core parallel rendering**, or run fewer instances. See [Troubleshooting](troubleshooting.md) if
audio crackles.

## Banners

Messages appear at the top of the window: a missing permission, an available update, an out-of-date Stream Deck plug-in,
or an audio engine error. Most have a button (**Open System Settings**, **Open Settings**, **Update Now**) and
**Dismiss** hides the message. Each one is explained in [Troubleshooting](troubleshooting.md).
