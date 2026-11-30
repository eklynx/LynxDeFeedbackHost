![Logo](./docs/images/icon_256x256.png)

# Lynx DeFeedback Host
[![CI](https://github.com/eklynx/LynxDeFeedbackHost/actions/workflows/ci.yml/badge.svg)](https://github.com/eklynx/LynxDeFeedbackHost/actions/workflows/ci.yml)

## Disclaimer:
This project is in no way affiliated with Alpha Labs LLC. It just uses their DeFeedback Audio Unit that they created and uses their logo for visual identification purposes only. 
## Purpose:
[Alpha Labs](https://www.alphalabsaudio.com/) has created a fantastic audio plugin to fight feedback in live sound situations for vocals. I plan on integrating a Mac Mini in my audio rig to run this plugin as well as other things. This computer will run headless without any screen or input devices, however. As a result of this decision I need a way to control the plugin or see the current state of the plugin's settings.   There are DAWs and plugin hosts that are controllable via mdi or OSC, but that doesnt get me a good picture of the current settings, nor does it let me add/modify the configuration.  So this application was born.  Its sole purpose is to run a low-profile, fast AudioUnit host just to run the DeFeedback plugin while giving me ways to adjust settings and instances using other means.  Currently it starts up a web host that can be used to change settings as well as control the plugin host, such as specify which audio device to use, how many instances are running, or which channels to use for input or output for each instance. The host also contains an [Elgato Stream Deck](https://www.elgato.com/us/en/s/explore-stream-deck) plugin that can be installed. It can be used to perform common tasks such as muting/bypassing an instance, or changing the strength parameter for the plugin.
## Requirements:
This app does NOT provide the de-feedback functionality itself.  It requires you to install AlphaLabs [De-Feedabck](https://www.alphalabsaudio.com/defeedback/) audio unit and have your own licence for it.
MacOS 27 or newer required due to usage of the new AVFAudio library function [withAudioUnit](https://developer.apple.com/documentation/avfaudio/avaudiounit/withaudiounit(_:\)-66uo7) that gives thread-safe access to the underlying audio unit.
iPad version is not currently possible as iOS requires AUv3 audio units and AlphaLabs has not provided one. As soon as an AUv3 version is available, I do plan on trying to adapt this application to iOS.

## Help:
The full user guide is built into the app (Help › DeFeedback Host Help) and online at <https://eklynx.github.io/LynxDeFeedbackHost/help/>. It covers every setting, the Stream Deck actions, shutdown, updates and troubleshooting. The pages are written in [`help/src`](help/src); see [docs/help-spec.md](docs/help-spec.md).

## Usage:
### The Application:
The application itself is fairly self-explanatory if you are familiar with audio processing.  The input and output devices, the buffer size, and the sample rate cannot be changed while the host is running.  The input and output devices must be operating at the same sample rate for the host to be enabled.  Instance can be created and deleted at any time, even while running.  Their input and output channels also can be changed live.  Settings pages allow for defining startup behavior (auto-start),  turning on/off the web server, configure auth settings for the web server, and installing the streamdeck plugin.
### The Web Host:
\*\*\* IMPORTANT \*\*\* : The web host is NOT a secured connection.  It uses simple HTTP Authentication headers if enabled, and is NOT encrypted.  Any decent malicious attacker could easily bypass the authentication and cause chaos.  DO NOT USE ON AN OPEN NETWORK!!!   Same rules for changing values as the application apply.   Settings pages are not accessible.
### The Stream Deck:
The Web Host MUST be active for stream deck support to work. 
Plugin-level settings are shared between all actions.  Changing values in one action changes them in all other actions.
- hostname: usually localhost if running on the same machine as the host application.  hostname or IP address on the machine. 
- port: the port the web server is running on, defaults to 8787
- username: if authentication is required, the specified username
- password: if authentication is required, the specified password

Currently three key actions and a shutdown key are supported (the shutdown key is described in the [Help](https://eklynx.github.io/LynxDeFeedbackHost/help/shutdown.html)):
- Mute - mutes a specified plugin instance on the host
  - Settings:
    - InstanceName: the name of the instance to mute/unmute.
  - States:
    - ![Unuted](./docs/images/unmuted.png) Unmuted
    - ![Muted](./docs/images/muted.png) Muted
- Bypass - bypasses the specified plugin instance just passing the input straight to the output.
  - Settings:
    - InstanceName: the name of the instance to bypass.
  - States:
    - ![Active](./docs/images/active.png) Active
    - ![Bypassed](./docs/images/bypassed.png) Bypassed
- Strength - Changes the strength parameter for the specified plugin instance to the desired value
  - Settings:
    - InstanceName: the name of the instance to set the strength value
    - Strength: the value that the plugin's strength parameter should be set.
  - States:
    - ![Strength Set](./docs/images/strength-set.png) Strength parameter matches the value for this action
    - ![Strength Unset](./docs/images/strength-unset.png) Strength parameter does not match the value for this action
    - ![Strength Bypassed Plugin](./docs/images/strength-bypassed-plugin.png) Plugin is bypassed
    - ![Strength Invalid](./docs/images/strength-invalid-value.png) Error state: invalid strength value in action settings

The Strength action also works as a dial on Stream Decks that have one (see [docs/streamdeck-encoder-spec.md](docs/streamdeck-encoder-spec.md)).

Plugin Error states:
- Cannot contact host. Check that host is running, web server is active and can be reached, and authentication settings are correct.
  - Example images  
    - ![Muted Disconnected](./docs/images/muted-disconnected.png) ![Bypass Disconnected](./docs/images/bypass-disconnected.png) ![Strength Set Disconnected](./docs/images/strength-set-disconnected.png) ![Strength Unset Disconnected](./docs/images/strength-unset-disconnected.png)
- Host is stopped.  Verify that the host's audio engine is running.
    - Example images  
      - ![Bypass Stopped](./docs/images/bypass-stopped.png) ![Mute Stopped](./docs/images/muted-stopped.png) ![Strength Stopped Set](./docs/images/strength-stopped-active.png)
- Invalid instance name.  Verify that the action's Instance Name references a valid instance in the host.
    - Example images  
      - ![Strength Invalid Instance](./docs/images/strength-invalid-instance.png) ![Unmuted Invalid Instance](./docs/images/unmuted-invalid-instance.png) ![Bypass Invalid Instance](./docs/images/bypass-invalid-instance.png)

### Permissions:
At startup the app asks for what it needs (Microphone, Local Network) so the prompts don't appear later while you're using it. Anything that isn't allowed, including Login Items awaiting approval when launch-at-login or restart-after-a-crash is on, shows a warning in the main window, in Settings › General › Permissions, and on the web page, and clears when you allow it. See [docs/permissions-spec.md](docs/permissions-spec.md).

### Updates:
Update checking is **off by default**. Turn it on in Settings › General › Updates and pick how often to check (hourly to weekly). The app checks at startup and on that schedule, and tells you in the main window, in Settings and on the web page when a newer version exists, with a link to that release's page on [GitHub](https://github.com/eklynx/LynxDeFeedbackHost/releases). Choose a **channel**: *Release* (default, fully tested), *Pre-release* (also builds with new features and fixes that aren't fully tested) or *Nightly* (every build). It never downloads or installs anything until you choose **Update Now** (also under the application menu: **Check for Updates…**). Updates use [Sparkle](https://sparkle-project.org). The web interface only reports availability; installing is done from the app. See [docs/updates-spec.md](docs/updates-spec.md). Debug and tuning switches (including a debug-only way to simulate an available update) are listed in [docs/debug-settings.md](docs/debug-settings.md).

## CI:
GitHub Actions (`.github/workflows/ci.yml`) builds the app unsigned and runs the unit tests (`DeFeedbackHostTests`) on every pull request and push to `main`, on GitHub's hosted `xcode-27` runner (override with the `RUNNER_LABEL` repository variable). Require the `ci-ok` check in branch protection. Version numbers are derived from git tags by `scripts/compute-version.sh`. See [docs/ci.md](docs/ci.md) and [docs/versioning-spec.md](docs/versioning-spec.md).

## Releasing:
Releases are made by hand from GitHub: Actions › **Release** › Run workflow. It computes the version from git tags, builds, signs with Developer ID, notarizes, publishes a GitHub Release with the DMG and adds the update to the Sparkle appcast. A *dry run* option does everything except publish. One-time setup (the `release` environment and its secrets) and recovery steps: [docs/release.md](docs/release.md); rules: [docs/release-spec.md](docs/release-spec.md).

### Nightlies:
Every night at 03:00 UTC, if `main` changed, a signed and notarized nightly build is published (a GitHub pre-release and the **Nightly** update channel in Settings › Updates). Only the newest 7 are kept. Nightlies are for trying work in progress, not for everyday use. See [docs/nightly-spec.md](docs/nightly-spec.md).

### Pre-releases:
Work that is developed but not tested enough for a full release can be published by hand as a pre-release (Actions › **Pre-release**), for example `0.2.0-beta.1`. It is offered to anyone who chose the **Pre-release** update channel in Settings › Updates; the newest 10 are kept. See [docs/prerelease-spec.md](docs/prerelease-spec.md).

## Donations Accepted:
As I am currently an unemployed software engineer I have not been able to afford buying a license to the DeFeedback Plugin.  All testing has been performed using the trial version.    If you find this project useful or at least promising, I do encourage you to donate!  Donations will be used to first purchase three copies of the DeFeedback plugin, one for my main development box, the others for my live sound rig for active usage/testing of this app, as well as a backup for my laptop, because any live sound engineer needs a backup for anything critical.  After that has been achieved, further donations will go to upgrading my live sound gear that this plugin directly interfaces with such as a new mixer and dante interfaces.
So if you wish to donate, click on the '[Sponsor](https://github.com/sponsors/eklynx)' button above!

## Future Features:
- Launch agent to keep the service running - High priority, med complexity.  I would want a launch agent service that just monitors if the application is still running, and starts it back up if it has crashed (but also obeying restart/shutdown signals for the system).  Or I could have a daemon mode for the service so it just runs as a service without the UI, and the UI would just be control of the background service. This is the final step for the full headless setup.
- I/O Recording - Med priority, Med-high complexity.  If weirdness happens through the plugin, it might be nice to have the before and after audio files to try to recreate the issue.  If i can implement recording of the input and output signals without sacrificing efficiency, this would be a good feature to add.
- Stereo support - Low Priority. Low Complexity. All my personal use cases are mono channels.  Need to ask Alpha Labs if the stereo channels actually learn with each other, or are completely separate processing anyway.  If separate, this can lower instances.
- Localization - Low Priority, Med Complexity. Add support for other languages. Started framework with error messages. 
## AI usage note:
AI was used to assist in creating this application.  That being said, AI was used as a tool, not a decision maker.   ***All*** code created by AI was analyzed by a human to validate behavior and to facilitate learning how the libraries used.  Application's functional layout was designed by a human. Almost all of the unit tests were generated by AI.  All were reviewed by a human (me) for validity, and code modified by hand where behavior was not as expected.  This is done to help avoid confirmation bias by the developer (me) solely designing their own tests.  I am also not a UI designer, so I have relied on AI to generate a functional Swift and Web UI using guidelines I specified.  If the AI generated code i did not understand the purpose, I asked it for clarification on why and either kept or modified the code myself to suit my needs. Comments added in code where AI was used.
## Legal:
I provide this as-is.  I cannot guarantee this does not blow up your system.  I am just making my best attempt at a useful tool to share to the world.  Use at your own risk!
Also, once again, this project is in no way affiliated with Alpha Labs LLC. It just uses the DeFeedback Audio unit that they created and uses their logo for identification purposes only.  
