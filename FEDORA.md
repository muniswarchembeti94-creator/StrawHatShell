# StrawHatShell on Fedora

This guide installs StrawHatShell on Fedora with Niri and Quickshell. Fedora
publishes both `niri` and `quickshell` packages; package versions vary by Fedora
release. See the [Fedora Niri package](https://packages.fedoraproject.org/pkgs/niri/niri/)
and [Fedora Quickshell package](https://packages.fedoraproject.org/pkgs/quickshell/quickshell/)
pages for current availability.

StrawHatShell's entry point is `shell.qml`. Its horizontal and vertical layouts
remain available alongside dashboard and island layouts. `bar-style.conf`
selects the current layout.

## 1. Install Fedora packages

On Fedora Workstation or another traditional Fedora installation, update first
and install the shell, compositor, terminal, and core utilities:

```sh
sudo dnf upgrade --refresh
sudo dnf install niri quickshell kitty \
  brightnessctl NetworkManager bluez \
  pipewire wireplumber playerctl \
  wl-clipboard cliphist libnotify cava jq curl util-linux procps-ng \
  xdg-utils xdg-user-dirs python3 python3-pillow python3-dbus python3-gobject
```

Optional feature packages can be added as needed:

```sh
sudo dnf install swww matugen gammastep ffmpeg ImageMagick \
  grim slurp wf-recorder ddcutil inotify-tools power-profiles-daemon
```

Some optional tools, including `wl-mirror` and `pywal`, may not be packaged for
every Fedora release. Check with `dnf info <package>` and skip unavailable
packages. StrawHatShell scripts also call standard `bash`, `sh`, `awk`, `sed`,
`coreutils`, `findutils`, and system utilities. If an optional panel reports a
missing command, install the Fedora package that provides it.

The Bluetooth helper `bt-connect.sh` needs `python3-dbus` and
`python3-gobject`. Install `kitty` for the terminal action used by the
StrawHatShell launcher. The included Niri bindings also call `ghostty`,
`nautilus`, a browser, and `rofi`/Flatpak as configured in the binding file;
install those applications or edit the corresponding shortcuts for your setup.

### Fedora Atomic desktops

On Silverblue, Kinoite, or another rpm-ostree based Fedora variant, layer the
same packages with `rpm-ostree install` instead of `dnf install`, then reboot
to the new deployment. Package availability can vary by image and release.

## 2. Enable the required services

NetworkManager and PipeWire are enabled by default on common Fedora desktop
installations. Keep your existing audio and network configuration if those
services already work. Enable Bluetooth if you use its controls:

```sh
sudo systemctl enable --now bluetooth
```

An active notification daemon is needed for notifications; Fedora desktop
environments normally provide one. Battery details use UPower, and lock-screen
authentication needs a working Polkit authentication agent in the session.
Power-profile controls require `power-profiles-daemon` and its service:

```sh
sudo systemctl enable --now power-profiles-daemon
```

Only enable that service if you installed and want to use it. Brightness,
Bluetooth, battery, monitor DDC/CI, and GPU panels also depend on supported
hardware and permissions.

## 3. Install StrawHatShell

Clone the repository into the Quickshell configuration directory:

```sh
mkdir -p ~/.config
git clone https://github.com/muniswarchembeti94-creator/StrawHatShell.git ~/.config/strawhat
```

If `~/.config/strawhat` already exists, keep or move it before cloning; Git
requires the clone destination to be absent or empty. Log out, select the Niri
session in your display manager, and log in. Start the shell from a terminal
first so startup messages are visible:

```sh
qs -p ~/.config/strawhat
```

Quickshell's `-p` option selects a configuration path. Keep the terminal open
while checking the shell. After it starts successfully, configure Niri to
launch it at login as described below.

## 4. Add the StrawHatShell Niri keybindings

[`niri/config.kdl`](niri/config.kdl) is the exported active configuration;
[`niri/strawhat-binds.kdl`](niri/strawhat-binds.kdl) and
[`niri/strawhat-style.kdl`](niri/strawhat-style.kdl) are its included files.
The config avoids publishing a home-directory username. The binding file
preserves shortcuts from the active Niri config. It includes
`Mod+T` (Ghostty), `Mod+Return` (Kitty), `Mod+Space` (StrawHat launcher),
`Mod+E` (Files), plus the existing application, window, focus, move, workspace,
audio, brightness, screenshot, and quit bindings.

Copy the binding and style files under new names so existing Niri files remain
untouched:

```sh
mkdir -p ~/.config/niri
cp ~/.config/strawhat/niri/strawhat-binds.kdl ~/.config/niri/strawhat-repo-binds.kdl
cp ~/.config/strawhat/niri/strawhat-style.kdl ~/.config/niri/strawhat-repo-style.kdl
```

Add this include to your existing `~/.config/niri/config.kdl`:

```kdl
include "strawhat-repo-binds.kdl"
include "strawhat-repo-style.kdl"
```

Niri resolves relative includes from its config directory. If your current
configuration already includes these settings or defines any of these
shortcuts, review and merge them so each shortcut is defined once. Treat
`niri/config.kdl` as a reference; do not copy it over your existing config or
replace other personal settings. The copy commands use new filenames and do
not replace existing binding or style files.

The bindings call StrawHatShell's launcher (`Mod+Space`), style picker
(`Mod+D`), power menu (`Mod+Shift+X`), wallpaper toggle (`Mod+W`), and dashboard
(`Mod+Y`) through Quickshell IPC. They start the shell separately below; use
`qs -p ~/.config/strawhat ipc call ...` for any IPC command you run manually.
After editing, validate the configuration with `niri validate`, then reload
Niri or log out and back in.

## 5. Start StrawHatShell with Niri

Add this startup entry to the existing `~/.config/niri/config.kdl` (or to the
file that owns startup settings if your config uses includes):

```kdl
spawn-at-startup "sh" "-lc" "exec qs -p \"$HOME/.config/strawhat\""
```

Keep existing startup commands and merge this line into the current config. Validate with
`niri validate`, then reload Niri or log out and back in.

The repository includes shell source and defaults, but not personal wallpapers
or runtime state stored under `~/.local/state/quickshell` and `~/.cache`. Set a
wallpaper from the shell after installation. The NixOS steps are in
[`NIXOS.md`](NIXOS.md).

## Notes

- `qs -p ~/.config/strawhat` uses the repository as the Quickshell config root.
- For logs, use the Quickshell logging command supported by your installed
  version (`qs log --help`).
- Feature availability depends on Fedora release, package repositories,
  hardware, and services. Check the package pages above if a package name is
  unavailable in your release.
