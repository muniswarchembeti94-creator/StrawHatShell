# ZenoShell port status

The launcher, power menu, and style picker are adapted to StrawHat and are loaded by `shell.qml`.

The upstream Dashboard and Popouts files are preserved under `unported/` as source references. They are deliberately stored with a `.source` suffix so Quickshell does not scan or load modules whose ZenoShell service and page dependencies are absent. StrawHat's existing DashboardBar, DashboardPeek, PopoutHost, and panel components remain active.

The dashboard source depends on ZenoShell services including Chrono, Media, OsdState, NotifCenter, SysStats, Compositor, UiState, Brightness, Notes, Capture, Settings, Network, Battery, Audio, NightLight, GameMode, ClipHist, and custom components such as `WifiPage`, `BluetoothPage`, `SoundPage`, `DisplayPage`, `MonitorsDash`, `ToolsDash`, `ControlTile`, `DayNotes`, `EqPanel`, `ClipCard`, and `SliderBar`. StrawHat equivalents do not cover all of those APIs or dashboard behaviors.

The popouts source depends on ZenoShell's UiState, Capture, Appearance, plus `qs.pages` controls/components including `WifiPage`, `BluetoothPage`, `SoundPage`, `DisplayPage`, `MonitorsPage`, `ToolsPage`, `CalendarPanel`, `NotifPanel`, `EqPanel`, `CaptureView`, `NameView`, `RecordView`, and `ThemeView`. StrawHat's PopoutHost already owns its network, Bluetooth, audio, brightness, battery, system, music, clipboard, and overview panels; loading the ZenoShell implementation would duplicate those controls.
