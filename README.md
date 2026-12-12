<p align="center">
  <img src="docs/images/icon.png" alt="EDID Override" width="128" height="128">
</p>

<h1 align="center">EDID Override</h1>

<p align="center">
  <b>Your monitor's real resolution, even behind a KVM.</b><br>
  Apply a custom EDID to an external display on Apple Silicon — from the menu bar or the command line. No privileged helper, no <code>/Library/Displays</code> override.
</p>

<p align="center">
  <img alt="Objective-C" src="https://img.shields.io/badge/Objective--C-ARC-438eff?style=flat-square&logo=apple&logoColor=white">
  <img alt="Platform" src="https://img.shields.io/badge/platform-macOS%20Apple%20Silicon-555?style=flat-square&logo=apple&logoColor=white">
  <img alt="Dependencies" src="https://img.shields.io/badge/dependencies-none-success?style=flat-square">
  <img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-green?style=flat-square">
</p>

<p align="center">
  <a href="#features">Features</a> ·
  <a href="#get-started">Get started</a> ·
  <a href="#command-line">CLI</a> ·
  <a href="#using-your-own-edid">Your own EDID</a> ·
  <a href="#how-it-works">How it works</a> ·
  <a href="#troubleshooting">Troubleshooting</a>
</p>

<p align="center">
  <img src="docs/images/menu.png" alt="EDID Override menu showing the display, its current mode, and that the override is active" width="326">
</p>

> [!NOTE]
> This is an independent project. It is not affiliated with Apple or
> BetterDisplay. The private API used here is undocumented and may change or be
> removed in a future macOS release.

<table>
<tr>
<td width="33%" valign="top">

### Why
Some KVMs, docks, and adapters do not forward the display's EDID. macOS then sees a generic display and offers only fallback modes — 1920x1080 instead of 2560x1080. Injecting the EDID at runtime restores the modes the panel supports.

</td>
<td width="33%" valign="top">

### Stays applied
The override is volatile: it is lost on unplug, KVM switch, or wake. The auto-apply agent puts it back within seconds, and starts at login.

</td>
<td width="33%" valign="top">

### Small and local
One Objective-C file, no dependencies, no sudo, no SIP change. It touches only the external display service and never modifies other apps or system files.

</td>
</tr>
</table>

## Features

<table>
<tr>
<td width="33%" valign="top">

### Status at a glance
<img src="docs/images/menu.png" alt="Main menu" width="100%">
<br><sub>The display, its current mode, whether the override is active, the target mode, and the auto-apply state. The menu bar icon shows a warning badge when the override is not active.</sub>

</td>
<td width="33%" valign="top">

### Pick a resolution
<img src="docs/images/menu-resolution.png" alt="Resolution submenu" width="100%">
<br><sub>Every mode the display offers, current one checked. The choice becomes the target that auto-apply keeps.</sub>

</td>
<td width="33%" valign="top">

### Bring your own EDID
<img src="docs/images/menu-edid.png" alt="EDID submenu" width="100%">
<br><sub>Use the built-in example or choose a raw, base64, or hex EDID file. It is validated before use, and <b>Show EDID Info</b> decodes it.</sub>

</td>
</tr>
</table>

## Everything in the box

<table>
<tr>
<td width="33%" valign="top">

#### Menu bar app
Apply, reset to factory, resolution picker, EDID picker, auto-apply toggle, open at login, and the agent log — one click each.

</td>
<td width="33%" valign="top">

#### Auto-apply agent
A per-user LaunchAgent that re-applies the EDID and target mode after reconnects, KVM switches, sleep, wake, and login.

</td>
<td width="33%" valign="top">

#### Command line
The same features as a CLI: `list`, `apply`, `reset`, `set-mode`, `watch`, `install-agent`, `edid-info`, and more.

</td>
</tr>
</table>

## Get started

Requires macOS on Apple Silicon (tested on macOS 27) and the Xcode Command Line
Tools. An external display must be connected.

Build the menu bar app and copy it to `~/Applications`:

```bash
make install-app
open ~/Applications/"EDID Override.app"
```

Then, from the menu bar icon:

1. Open **EDID** and choose your monitor's EDID file (or keep the built-in example if it matches your display).
2. Click **Apply EDID Override**. The display renegotiates, so expect a brief flicker.
3. Pick your mode under **Resolution**.
4. Turn on **Keep Applied Automatically** and **Open at Login**.

`make app` builds the app into `build/` without installing it. The app runs the
CLI for every action, so both behave the same. Settings live in the
`local.edid-override.settings` defaults domain. On first launch the app reads
its settings from an installed agent.

> [!WARNING]
> Do not run another custom-EDID tool, such as BetterDisplay's EDID override, at
> the same time. Two programs that own the same display EDID fight each other.

## Command line

Build the CLI, and optionally install it into `~/.local/bin`:

```bash
make
make install
```

```bash
./edid-override list                     # displays, modes, agent state (read-only)
./edid-override list --all-modes
./edid-override edid-info                # decode the built-in or supplied EDID
./edid-override apply --dry-run          # preview without touching the display
./edid-override apply --edid-file edids/uw-2560x1080.b64
./edid-override set-mode --width 1920 --height 1080
./edid-override reset                    # back to the factory EDID
./edid-override watch                    # re-apply on reconnect, KVM switch, wake
./edid-override install-agent            # run watch as a LaunchAgent at login
./edid-override uninstall-agent --purge  # remove it, plus the copied binary and EDID
./edid-override menu                     # run the menu bar app from the CLI
```

| Option | Meaning |
|--------|---------|
| `--edid <base64\|hex\|path>` | EDID to apply (default: built-in example) |
| `--edid-file <path>` | Read the EDID from a file (base64, hex, or raw) |
| `--location <name>` | `DCPAVServiceProxy` location (default: `External`) |
| `--display-id <id>` | `CGDirectDisplayID` (default: match the EDID vendor and product) |
| `--width <n>` / `--height <n>` | Mode size in pixels (default: 2560 x 1080) |
| `--refresh <hz>` | Mode refresh rate (default: 60; 59.98 also matches) |
| `--hidpi` | Select a HiDPI mode (default: off) |
| `--no-mode` | Apply the EDID only; do not set a display mode |
| `--dry-run` | Show what `apply` would do |
| `--all-modes` | List every mode |
| `--interval <seconds>` | `watch` poll interval (default: 3) |

Run `./edid-override --help` for every command and option.

## Using your own EDID

The repository ships an example EDID for a UW 2560x1080 panel (vendor `DNS` /
`0x11d3`, product `0x0a80`, DTD 2560x1080 @ 59.98 Hz). Do not apply it to a
different display. See [edids/README.md](edids/README.md).

Pass your own EDID as a raw 128-byte (or 256-byte) binary, base64, or hex file,
or choose it from the **EDID** menu:

```bash
./edid-override edid-info --edid-file /path/to/your-display.edid   # validate first
./edid-override apply --edid-file /path/to/your-display.edid
./edid-override apply --edid "AP///////w..."                        # inline base64 or hex
```

The tool checks the header and every block checksum before it applies an EDID.

## How it works

1. Find the external `DCPAVServiceProxy` in the IORegistry.
2. Create an `IOAVService` for that node with `IOAVServiceCreateWithService()`.
3. Call `IOAVServiceSetVirtualEDIDMode(service, &mode, edid)` with `mode = 1` and the EDID as `CFData`.
4. Wait for the new mode to appear, then select it with `CGDisplaySetDisplayMode()`.
5. Reset uses `IOAVServiceSetVirtualEDIDMode(service, NULL, NULL)`.

The same private call sequence is used by other custom-EDID tools. This project
is an independent implementation and does not modify or bypass any other
application.

**Auto-apply.** `watch` checks the display every few seconds, listens for
CoreGraphics display reconfiguration and system wake, and re-applies the EDID
and target mode when the mode disappears. `install-agent` copies the binary and
EDID to `~/Library/Application Support/EDIDOverride/` and installs
`~/Library/LaunchAgents/local.edid-override.plist`. The agent runs as your user,
starts at login, and logs to `~/Library/Logs/edid-override.log`. After a
rebuild, run `install-agent` again (or toggle auto-apply in the menu) to update
the installed copy.

**Legacy plist.** `legacy-plist` generates an old-style `/Library/Displays`
override plist. Apple Silicon generally ignores it, so it is only a fallback for
Intel Macs or older macOS versions. Installing it needs root and is not done
automatically:

```bash
./edid-override legacy-plist --vendor 0 --product 0 --out /tmp/DisplayProductID-0
```

## Troubleshooting

**`no External DCPAVServiceProxy found`** — The external display is not
connected or the KVM is switched away. Connect it and run `./edid-override list`
again.

**`IOAVServiceSetVirtualEDIDMode failed: 0x...`** — The private API may not be
available on this macOS version, or the service is in an unexpected state.
Reconnect the display and run `./edid-override reset` first.

**The EDID applies but the mode does not appear** — Check the EDID with
`edid-info`, and confirm the width, height, and refresh rate with `list
--all-modes`. Some EDIDs expose 59.98 Hz instead of 60.00 Hz; the default
tolerance accepts both.

**The menu bar icon shows a warning badge** — The override is not active. Click
**Apply EDID Override**. If auto-apply is on and the badge stays, restart the
agent and check the log:

```bash
launchctl kickstart -k gui/$(id -u)/local.edid-override
tail -50 ~/Library/Logs/edid-override.log
```

## Safety

- Applying an EDID renegotiates the display. Save your work and expect a flicker.
- A wrong EDID can leave a display in an unusable mode. If that happens, run `./edid-override reset`, unplug and replug the display, or reboot.
- The tool only touches the external `DCPAVServiceProxy` by default. It does not modify any application, its preferences, or system files.
- No sudo, SIP change, or code-signing entitlement is needed for the runtime EDID injection.
- Use this at your own risk. There is no warranty.

## Layout

```
src/main.m                 CLI, menu bar app, EDID parsing, IOAVService calls, watcher
src/Info.plist             App bundle metadata for `make app`
assets/make-icon.m         Draws the app icon (`make icon`)
assets/AppIcon.icns        App icon
edids/uw-2560x1080.b64     Example 128-byte EDID (base64)
docs/images/               README screenshots
Makefile                   Build the CLI and the app
```

## License

[MIT](LICENSE)
