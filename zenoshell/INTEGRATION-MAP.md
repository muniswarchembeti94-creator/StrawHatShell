# ZenoShell → StrawHat integration map

## Upstream provenance and source integrity

- Repository: <https://github.com/mohamedmousamm777-eng/ZenoShell>
- Integrated upstream version: 1.2.0
- Commit: `0ba2f69bc55c1da53d6f8ca02d69458e6e76fe1f` (2026-11-21)
- The complete upstream `quickshell/` tree is retained at `upstream/`.
- `upstream/UPSTREAM-MANIFEST.json` records every Git blob SHA and size. Verification against GitHub's blob hashes: 201/201 present and matching.
- `upstream/UPSTREAM.md` records retrieval details.

## Active component graph

| User-facing part | Active implementation | Entry / ownership |
|---|---|---|
| Zeno Island Bar | Upstream `bar/Bar.qml`, `widgets/Clock.qml`, island widgets and animation assets | `shell.qml`, selected by `Config.layoutMode == "island"` |
| Zeno Dashboard | Upstream `widgets/DashIsland.qml` and `widgets/DashPage.qml`, real page/widget modules | `shell.qml`, selected by `Config.layoutMode == "dashboard"`; `dashboard toggle` opens the dashboard |
| Zeno Launcher | Upstream `widgets/LauncherView.qml`, `services/Apps.qml`, `services/Search.qml` and `launcher/LauncherIpc.qml` | Embedded in island/dashboard popouts; `LauncherHost.qml` hosts the same view for StrawHat's horizontal bar |
| Zeno popouts | Upstream `widgets/Popouts.qml`, `pages/*.qml` and upstream widget dependencies | Hosted by Island Bar; compatible controls also hosted over StrawHat's vertical rail |
| StrawHat horizontal and vertical layouts | Existing `Bar.qml`, `VerticalBar.qml`, `Rail.qml`, `PopoutHost.qml` | Still selected through StrawHat `Config.qml` |
| Wallpaper and Matugen | Existing `wallpaper/WallpaperManager.qml`, `theme-switcher/Theme.qml` and theme switcher | Existing `shell.qml` instances retained; Zeno semantic colors are derived in `theme/Theme.qml` from the live Matugen palette |
| Power menu | Existing StrawHat `PowerMenu.qml` | Existing `power toggle` IPC and rail button retained; Zeno PowerView is not shown as a second menu |
| Niri | Existing `Niri.qml`; upstream `services/Compositor.qml` uses StrawHat workspace/focus state | Existing Niri IPC/event stream retained |
| Layout persistence | Existing `Config.qml` and `bar-style.conf` | Extended with `island`; `horizontal`, `vertical`, and `dashboard` remain supported |

## Service dependency map

| Zeno service/API | Integration decision | Notes |
|---|---|---|
| `Style` | Adapted to StrawHat `Config.qml` | Maps island/horizontal/dashboard/vertical to Zeno's island/classic/dash/side style IDs. |
| `Theme`, `Appearance` | Adapted | Zeno theme recipes consume StrawHat's live Matugen colors. Zeno's pywal theme writer is disabled; recipe selection does not replace wallpaper-derived colors. |
| `Compositor` | Adapted to StrawHat `Niri.qml` for Niri | Workspace list/focus and event notifications are shared. Hyprland branch remains from upstream for compatibility. |
| `Brightness` | Adapter to StrawHat `BrightnessState.qml` | Read, refresh and set-percent operations use the existing brightness state/process. |
| `ClipHist` | Upstream service reused behind StrawHat `ClipState.qml` adapter | Both clip-history views share one cliphist process/cache. |
| `UiState` | Upstream state retained for Zeno panels | Shared by Zeno Island, Dashboard, Launcher and popouts; StrawHat PowerMenu state is synchronized. |
| `Apps`, `Search` | Upstream services | Required for full launcher search, sectors, favorites and actions. |
| `Audio`, `Network`, `Battery`, `Media`, `Displays`, `Ddc`, `NightLight`, `GameMode`, `Capture`, `Notes`, `Weather`, `SysStats`, `Toast`, notification and recording services | Upstream services retained for their dependent upstream pages/widgets | These are separate Zeno service implementations where StrawHat did not expose a compatible service API. Do not run corresponding duplicated Zeno controls outside the Zeno popouts. |
| `Power` / `PowerView` | Action service retained; menu view not loaded | User-facing menu stays StrawHat's existing `PowerMenu.qml`. |
| `LiveWall`, Zeno wallpaper picker/settings | Not connected to the shell | StrawHat's wallpaper switcher and Matugen engine remain the sole wallpaper/theme pipeline. |
| Zeno lockscreen, first-run wizard, and broad settings window | Source retained, not activated by the StrawHat shell | Avoids replacing existing session/persistence flows. These are outside the requested Island/Dashboard/Launcher/Popouts integration. |

## Compatibility routes

- `VerticalBar.qml` keeps the existing StrawHat rail and old clipboard panel. Common overview, media, tools, Wi-Fi, Bluetooth, sound and display rail actions open the corresponding Zeno panel. The rail's power action continues to use StrawHat `PowerMenu.qml`.
- Horizontal StrawHat bar launcher actions open the actual upstream `LauncherView` through `LauncherHost.qml`; the island/dashboard use the upstream popout host.
- The existing wallpaper manager remains in `shell.qml`; the Zeno theme adapter reads the current Matugen `Theme` palette.
- The old root StrawHat `AppLauncher.qml`, `DashboardPeek.qml`, `DashboardBar.qml` and `BarStyleSwitcher.qml` were removed from the active tree. A pre-change full archive supports rollback.

## Validation status

- QML parser pass: `qmlformat-qt6` parsed every active `.qml` file without syntax errors.
- Active-shell `qmllint-qt6` pass: with a temporary module index for Quickshell's runtime-generated `qs.*` modules, the active shell graph had zero syntax errors and zero unresolved imports/components. The full-tree lint still reports dynamic-type/property warnings and QProcess exit-status signal warnings, so it is not a clean type-analysis pass.
- Runtime launch attempted only after the parser pass. It could not reach QML runtime: the execution environment denies Wayland display creation (`Failed to create wl_display`, then Qt could not initialize Wayland/XCB). An offscreen attempt also failed because Quickshell has no `PanelWindow` backend without a Wayland compositor. No existing Quickshell instance was running, so no user shell was restarted.
- Therefore startup, interactive layout checks and IPC calls remain unverified. Do not treat this integration as runtime-validated until launched in the user's Wayland session and the three IPC toggles and layouts are exercised.

## Backup and rollback

Full pre-integration snapshot: `../backups/zenoshell-port-20261212-143543.tar.gz` relative to this directory's parent (`.config/strawhat`). Restore with:

```sh
tar -xzf "$HOME/.config/strawhat/backups/zenoshell-port-20261212-143543.tar.gz" -C "$HOME/.config"
```
