# StrawHatShell

**StrawHatShell** is a One Piece-inspired Quickshell desktop shell with a gold
and dark palette, interactive system panels, launcher, timer, weather, and
multiple layouts. It includes the **vertical rail** and **horizontal bar**
layouts; change between them from the shell's style controls or
`~/.config/strawhat/bar-style.conf`.

Current project version: **0.1.0** (see [`VERSION`](VERSION)).

## Screenshots

No screenshot files are included yet. Add screenshots under `docs/screenshots/`
and link them here when available.

## Requirements

- Linux with a Wayland session
- [Quickshell](https://quickshell.org/) and its Qt Quick modules
- Niri for the primary integration (some components also support Hyprland)
- A notification daemon and common desktop tools: `qt6`, `brightnessctl`,
  `NetworkManager`/`nmcli`, BlueZ/`bluetoothctl`, PipeWire, `playerctl`,
  `wl-clipboard`, `cliphist`, `libnotify`, `cava`, `jq`, `curl`, and `util-linux`
- Optional features use tools such as `matugen`, `gammastep`, `ffmpeg`,
  `grim`, `slurp`, `wl-mirror`, and `power-profiles-daemon`

The exact tool set depends on enabled panels and hardware. Brightness controls
need a supported backlight device; audio and Bluetooth controls need their
respective services running.

Install details and package lists are available in [`NIXOS.md`](NIXOS.md) and
[`FEDORA.md`](FEDORA.md). Both guides explain how to install the Niri files
without replacing an existing Niri configuration.

## Install on NixOS

1. Install Niri and Quickshell in your NixOS or Home Manager configuration,
   together with the tools listed above. Package availability and names can
   vary between nixpkgs channels; check the channel you use.
2. Clone this repository into the Quickshell configuration directory:

   ```sh
   mkdir -p ~/.config
   git clone https://github.com/muniswarchembeti94-creator/StrawHatShell.git ~/.config/strawhat
   ```

   If `~/.config/strawhat` already exists, move or back it up first; `git clone`
   requires the destination not to exist.
3. Start it from a terminal to inspect startup messages:

   ```sh
   qs -p ~/.config/strawhat
   ```

   `-p` selects a configuration path. If your Quickshell package provides a
   differently named executable, use the command documented by that package.
4. After it starts correctly, add the Niri startup command below. For the
   preserved Niri shortcuts, follow the keybinding section in [`NIXOS.md`](NIXOS.md)
   or [`FEDORA.md`](FEDORA.md). Log out and back in, or reload Niri, to apply
   the changes.

The clone restores the shell source and its defaults. User state under
`~/.local/state/quickshell`, caches, local wallpapers, and machine-specific
Niri settings are intentionally not included; configure those on the new
system. Set a wallpaper from the shell's wallpaper controls after installation.

## Install on Fedora

On Fedora Workstation, install Niri, Quickshell, and StrawHatShell's core
utilities, then clone and launch the shell:

```sh
sudo dnf upgrade --refresh
sudo dnf install niri quickshell kitty brightnessctl NetworkManager bluez \
  pipewire wireplumber playerctl wl-clipboard cliphist libnotify cava jq curl \
  util-linux procps-ng xdg-utils xdg-user-dirs python3 python3-pillow \
  python3-dbus python3-gobject
mkdir -p ~/.config
git clone https://github.com/muniswarchembeti94-creator/StrawHatShell.git ~/.config/strawhat
qs -p ~/.config/strawhat
```

Log into the Niri session before launching the shell. For optional tools,
services, Fedora Atomic desktops, Niri startup, and Niri file installation,
follow [`FEDORA.md`](FEDORA.md).

## Niri integration

Add this to `~/.config/niri/config.kdl` (or the file included by it):

```kdl
spawn-at-startup "sh" "-lc" "exec qs -p \"$HOME/.config/strawhat\""
```

The [`niri/`](niri/) directory contains the exported Niri configuration,
keybindings, and style include. It preserves shortcuts including `Mod+T`,
`Mod+Return`, `Mod+E`, and `Mod+Space`. Do not copy `niri/config.kdl` over an
existing config. The platform guides show how to copy the include files under
new names and add their includes to your existing config. Use
`qs -p ~/.config/strawhat ipc` to inspect available Quickshell targets.

## Project notes

- `shell.qml` is the Quickshell entry point.
- `bar-style.conf` stores the selected layout (`vertical`, `horizontal`,
  `dashboard`, or `island`).
- Configuration files contain defaults, not personal wallpaper files or
  persisted application state.
- `zenoshell/` contains adapted components and the preserved upstream source.
  StrawHat's vertical rail and horizontal bar remain available alongside the
  island and dashboard layouts. See `zenoshell/PORTING.md` and
  `zenoshell/INTEGRATION-MAP.md` for the integration details.
- Upstream ZenoShell source is by
  [mohamedmousamm777-eng/ZenoShell](https://github.com/mohamedmousamm777-eng/ZenoShell),
  pinned to the version and commit recorded in
  `zenoshell/upstream/UPSTREAM.md`. The upstream MIT license and its notice are
  preserved in [`ZenoShell-LICENSE`](ZenoShell-LICENSE).
- `zenoshell/upstream/UPSTREAM-MANIFEST.json` records the retained upstream
  file hashes and sizes. StrawHatShell's own source is separate from that
  upstream license notice.
