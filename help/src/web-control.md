---
title: Web Control
order: 6
summary: Controlling the host from a browser, signing in, and the security limits of the web page.
---

The app can serve a web page so you can run the host from a phone, tablet or laptop on the same network. It is also what
the [Stream Deck](stream-deck.md) talks to.

> **IMPORTANT: the web page is not secure.** It uses plain HTTP, which is **not encrypted**, and a simple sign-in that a
> determined person on the same network could bypass. **Do not use it on an open or untrusted network.** Use a private
> network you control, such as a dedicated router for your audio rig.

## Turning it on

Open **Settings › Web Control**.

- **Enable web server**: starts or stops the server.
- **Port**: the port number it uses (8787 by default). Pick another if something else already uses it.
- **Require sign-in**: when on, the page asks for a **Username** and **Password**. The password is stored in the Mac's
  Keychain.
- **Allow unauthenticated from localhost (i.e. Stream Deck connections)**: lets programs on the same Mac, such as the
  Stream Deck app, connect without signing in. Leave this on if your Stream Deck is plugged into this Mac and you turn on
  sign-in.

The **Status** section shows the **Address** to type into a browser, how many devices are **Connected**, or that the
server is **Not running**. Other devices can only connect if **Local Network** is allowed
([First run and permissions](first-run.md)).

## What you can do on the page

- Run and stop the host; change the devices, sample rate and buffer size (while stopped).
- Add and remove instances, and set each one's channels, mute and bypass.
- See warnings, DSP load, and underrun and peak counts.
- See whether an update is available. The page only reports it; install updates from the app ([Updates](updates.md)).
- Use the **Shutdown** panel if the shutdown command is allowed ([Shutdown](shutdown.md)).

The same rules as the app apply: the devices, sample rates and buffer size can't change while the host is running.

## What you can't do on the page

Change **Settings**. They are only available in the app on the Mac.

If the page won't load, see [Troubleshooting](troubleshooting.md).
