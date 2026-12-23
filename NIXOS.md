# StrawHatShell on NixOS

This guide covers running the existing StrawHatShell tree on NixOS with Niri and
Quickshell. It complements `README.md` and does not change the shell's QML,
configuration, layout, or upstream reference files.

StrawHatShell's entry point is `shell.qml`. `Config.qml` supports the existing
`horizontal` and `vertical` layouts, as well as `dashboard` and `island`. The
selected layout is saved in `bar-style.conf`; leave it as it is to retain the
current choice, or select another layout in the shell's style controls.

## NixOS packages and services

Add packages to `environment.systemPackages` in `/etc/nixos/configuration.nix`
or to the corresponding Home Manager package list. Package names below are
nixpkgs attribute names; check the channel pinned by your system if an
attribute has changed.

### Shell and Qt

- `quickshell` — provides the `qs` command, the QML runtime, and the Quickshell
  modules used here (`Io`, `Wayland`, `Bluetooth`, `Networking`, `Services.*`,
  and `Widgets`). Use the Qt 6 build from nixpkgs. The imports are supplied by
  Quickshell; do not add arbitrary Qt modules to `QML_IMPORT_PATH`.
- `niri` — compositor and the `niri msg` interface used for workspaces,
  outputs, keyboard layouts, screenshots, and window focus.
- `noto-fonts` — the UI explicitly requests **Noto Sans**. A monospace font is
  also used for clocks and small labels; `noto-fonts` provides Noto Sans Mono.
  `noto-fonts-color-emoji` is recommended for emoji coverage, and
  `noto-fonts-cjk-sans` is optional for CJK text. Keep fontconfig enabled.
- `kitty` — used when the shell opens a command in a terminal. You can install
  another terminal, but the current launcher directly invokes `kitty` for that
  action.

Quickshell's Qt Quick and Wayland requirements are normally part of the
`quickshell` package closure. NixOS supplies the Wayland session libraries.
If you use a custom Quickshell build, make sure it includes Qt Quick, Qt Quick
Controls, Qt Quick Layouts, Qt Wayland/Layer Shell support, and the Quickshell
modules listed above.

### Core utilities and feature-specific tools

| Nix package | Used for |
| --- | --- |
| `brightnessctl` | Laptop backlight controls; hardware device and permissions must support it. |
| `networkmanager` | `nmcli` Wi-Fi and network controls. |
| `bluez` | `bluetoothctl`; Bluetooth also needs the BlueZ service enabled. |
| `pipewire` and `wireplumber` | Audio service. The shell uses PipeWire directly and `pactl` compatibility commands for recording/audio profiles. |
| `playerctl` | MPRIS media control fallback and player actions. |
| `wl-clipboard` | `wl-copy` and `wl-paste`, including clipboard history and screenshot copies. |
| `cliphist` | Clipboard history storage and decoding. |
| `libnotify` | `notify-send` notifications. |
| `mako` | Example Wayland notification daemon; another `org.freedesktop.Notifications` daemon is also suitable. |
| `cava` | Audio spectrum visualizer. |
| `jq` | JSON parsing in Niri screenshot and capture helpers. |
| `curl` | Network-backed shell features and download/helper requests. |
| `util-linux` | Common utilities including `setsid`; standard shell/core tools are also used. |
| `procps` | Process listing and control utilities (`top`, `pgrep`, `pkill`). |
| `xdg-utils` | `xdg-open`; `xdg-user-dirs` supplies `xdg-user-dir` for the Pictures directory. |
| `python3` | Theme helper scripts. |
| `python3Packages.pillow` | Optional wallpaper sampling fallback in the Python theme helper. |
| `python3Packages.dbus-python` and `python3Packages.pygobject3` | Bluetooth pairing helper `bt-connect.sh`, which uses BlueZ D-Bus and GLib. |

These packages support optional features; install them if you want those
features enabled:

| Nix package | Optional feature |
| --- | --- |
| `swww` or `awww` | Static wallpaper transitions and the Niri overview backdrop. The scripts prefer `awww` when both are present, otherwise `swww`. |
| `pywal` | Wallpaper-derived terminal palette (`wal`). |
| `matugen` | Matugen palette generation in wallpaper/theme flows. |
| `gammastep` | Night-light color temperature. |
| `ffmpeg` | Video/GIF wallpaper still frames and merging paused screen recordings. |
| `imagemagick` | Wallpaper blur and color sampling (`magick` or `convert`). |
| `grim` and `slurp` | Wayland screenshots and selecting an area for capture. |
| `wf-recorder` | Screen recording. |
| `wl-mirror` | Mirroring an output from the display controls. |
| `ddcutil` | External monitor brightness over DDC/CI, where supported. |
| `inotify-tools` | Efficient theme and Pywalfox file watching. |
| `power-profiles-daemon` | Power profile controls; enable its service if you install it. |
| `nvidia-settings` or NVIDIA driver utilities | `nvidia-smi` hardware statistics on NVIDIA systems. |

The shell also invokes standard commands such as `bash`, `sh`, `awk`, `sed`,
`coreutils`, `findutils`, `grep`, `gawk`, `gnused`, and `systemd` commands. NixOS
provides the system command environment for session applications; if a command
is missing from the graphical session's `PATH`, add its package to the system
or user profile and log in again. `niri` is required for this guide's Niri
integration. Hyprland-only calls are compatibility branches and are not needed
for a Niri session.

### Services and hardware

Enable the services the shell calls into:

- NetworkManager for Wi-Fi (`nmcli`).
- BlueZ for Bluetooth (`bluetoothctl`).
- PipeWire with WirePlumber for audio and MPRIS-facing media features.
- A notification daemon such as Mako.
- `power-profiles-daemon` only if you install and use its power profile panel.

Backlight, Bluetooth, battery, DDC/CI, GPU statistics, and media controls depend
on hardware and the relevant service/device being available. DDC/CI may need to
be enabled in a monitor's on-screen menu. Battery details are read through
UPower; enable `services.upower.enable` when your NixOS configuration does not
already provide it. The shell's lock screen and authentication UI also require
a working Polkit authentication agent in the desktop session.

## Example NixOS configuration

Merge the relevant settings into your existing NixOS configuration. This is a
desktop service and package example, not an installation or disk setup recipe.

```nix
{ pkgs, ... }:
{
  programs.niri.enable = true;

  networking.networkmanager.enable = true;
  hardware.bluetooth.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };
  services.upower.enable = true;

  fonts.packages = with pkgs; [
    noto-fonts
    noto-fonts-color-emoji
    noto-fonts-cjk-sans
  ];

  environment.systemPackages = with pkgs; [
    quickshell niri kitty
    brightnessctl networkmanager bluez
    pipewire wireplumber playerctl
    wl-clipboard cliphist libnotify mako
    cava jq curl util-linux procps xdg-utils xdg-user-dirs
    python3 python3Packages.pillow
    python3Packages.dbus-python python3Packages.pygobject3
    swww pywal matugen gammastep ffmpeg imagemagick
    grim slurp wf-recorder wl-mirror ddcutil inotify-tools
  ];
}
```

Remove optional packages you do not need. `pipewire`, `networkmanager`, `bluez`,
and `power-profiles-daemon` are services as well as packages; adding a package
alone does not enable its daemon. If you already have PipeWire or another
notification daemon configured, keep the existing service setup instead of
duplicating it. Apply configuration changes using your normal NixOS workflow.

## Clone and launch StrawHatShell

After NixOS is installed and you are logged into the Niri Wayland session:

```sh
mkdir -p ~/.config
git clone https://github.com/muniswarchembeti94-creator/StrawHatShell.git ~/.config/strawhat
qs -p ~/.config/strawhat
```

If the directory already exists, keep or move it before cloning; Git requires the destination
directory to be absent or empty. Run `qs -p ~/.config/strawhat` from a terminal
first so startup messages are visible. The `-p` option selects a configuration
path, and the command uses the repository directory as the Quickshell config
root.

The repository includes the shell source and defaults, but not personal
wallpapers or runtime state stored under `~/.local/state/quickshell` and
`~/.cache`. Bring those over separately if you want them, and check Niri's
configuration and display settings on the new machine.

## Niri startup example

Add this to your Niri config, usually `~/.config/niri/config.kdl`. If the file
uses `include`, place it in the included file that owns startup and keybinds.
The `spawn-at-startup` command starts the existing Quickshell configuration
after Niri opens the Wayland session:

```kdl
spawn-at-startup "sh" "-lc" "exec qs -p \"$HOME/.config/strawhat\""
```

Keep existing startup commands. Restart or reload Niri after editing. The optional Pywalfox watcher
also expects `pywalfox` and `inotifywait` on `PATH`; use the Pywalfox native
messaging package or installation method supported by your browser and NixOS
channel if you want browser palette updates.

The `launcher`, `power`, and `dashboard` IPC targets are provided by the shell.
The dashboard target selects and opens the dashboard layout; the horizontal
and vertical layouts remain selectable from the shell's style controls, and
their saved value remains in `bar-style.conf`.

## StrawHatShell Niri keybindings

[`niri/config.kdl`](niri/config.kdl) is the exported active configuration;
[`niri/strawhat-binds.kdl`](niri/strawhat-binds.kdl) and
[`niri/strawhat-style.kdl`](niri/strawhat-style.kdl) are the included files.
The config was generalized to avoid publishing a home-directory username. The
binding file preserves the shortcuts from the active Niri configuration. It includes
`Mod+T` (Ghostty), `Mod+Return` (Kitty), `Mod+Space` (StrawHat launcher),
`Mod+E` (Files), and the remaining app, window, focus, move, workspace, audio,
brightness, and screenshot shortcuts.

To install the included keybindings and style without overwriting existing
Niri files, copy them under new names:

```sh
mkdir -p ~/.config/niri
cp ~/.config/strawhat/niri/strawhat-binds.kdl ~/.config/niri/strawhat-repo-binds.kdl
cp ~/.config/strawhat/niri/strawhat-style.kdl ~/.config/niri/strawhat-repo-style.kdl
```

Then add these lines to `~/.config/niri/config.kdl`:

```kdl
include "strawhat-repo-binds.kdl"
include "strawhat-repo-style.kdl"
```

If the current config already includes these settings or defines any of these
shortcuts, review and merge them so each shortcut is defined once. Treat
`niri/config.kdl` as a reference; do not copy it over your active config or
replace other personal settings. Validate with `niri validate` before
reloading Niri.

## Notes

- Use `qs ipc` to inspect the IPC targets exposed by the installed Quickshell
  version.
- Shell scripts assume utilities can be found in the session `PATH`, as is
  typical on NixOS for system packages. If a script reports a missing command,
  check the package is installed and that Niri inherited the updated session
  environment.
- Fedora setup is documented in [`FEDORA.md`](FEDORA.md).
