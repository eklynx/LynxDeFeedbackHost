---
title: Shutdown
order: 8
summary: Shutting the Mac down from the web page or a Stream Deck, and the safeguards that prevent accidents.
---

For a headless Mac you can't reach easily, DeFeedback Host can shut the Mac down from the web page or from a Stream Deck
key. Because that is hard to undo, it is **off by default** and has safeguards.

## Turning it on

In **Settings › General › Shutdown**:

- **Allow the shutdown command**: until this is on, shutdown requests are refused.
- **Test mode (don't really shut down)**: every check and every step works exactly as normal, but the Mac stays up. Use
  it to practise and to check your setup. A note on the page and keys says that test mode is on.
- **Shutdown phrase**: the words that must accompany a shutdown. The default is `shutdown now`. It is **case-sensitive**
  and must match exactly, spaces included. It can't be empty.

> The phrase is a guard against accidents, **not a password**. It is shown on the web page so you can see what to type.
> Anyone who can reach the web page can read it, so don't rely on it to keep strangers out. Use the sign-in and a private
> network for that ([Web Control](web-control.md)).

## From the web page

The **Shutdown** panel (only shown while shutdown is allowed) asks you to type the phrase before it will act.

## From a Stream Deck

Hold the **Shutdown** key and tap the red **magic key** several times in a row. The magic key moves, so a stray press
won't do it.

## The Automation permission

Shutting down uses macOS's System Events, which needs the **Automation** permission. The app asks for it as soon as
shutdown is allowed and test mode is off. If you said No, grant it under
**System Settings › Privacy & Security › Automation** ([First run and permissions](first-run.md)). Until then a warning
shows and the Mac won't shut down.

## Tip

Switch on **Test mode** first, try it from the web page and the Stream Deck, and only turn test mode off when you're sure.
