import QtQuick
import Quickshell
import Quickshell.Io
import "theme-switcher" as ThemeSwitch
import "wallpaper" as Wallpaper
import "zenoshell/services" as ZServices
import qs.bar as ZenoBar
import qs.launcher as ZenoLauncher
import qs.services as Zeno

ShellRoot {
    Component.onCompleted: Zeno.Style.config = Config

    ThemeSwitch.ThemeSwitcher {
        id: themeSwitcher
    }

    Wallpaper.WallpaperManager {
        theme: themeSwitcher.theme
    }

    // ZenoShell owns the launcher and style picker; StrawHat keeps its existing power menu.
    ZenoLauncher.LauncherIpc {}
    ZenoBar.StylePicker {}
    LauncherHost {}
    PowerMenu {}

    IpcHandler {
        target: "bar-style"
        function toggle(): void { Zeno.Style.togglePicker() }
    }

    IpcHandler {
        target: "dashboard"
        function toggle(): void {
            if (Config.layoutMode !== "dashboard") Config.setLayout("dashboard")
            Zeno.UiState.dashboardScreen = Zeno.Compositor.focusedMonitor
            Qt.callLater(() => Zeno.UiState.dashboardToggle++)
        }
    }

    IpcHandler {
        target: "power"
        function toggle(): void { ZServices.Power.toggle() }
    }

    Variants {
        model: Config.layoutMode === "horizontal" ? Quickshell.screens : []
        Bar {}
    }

    Variants {
        model: Config.layoutMode === "vertical" ? Quickshell.screens : []
        VerticalBar {}
    }

    Variants {
        model: (Config.layoutMode === "island" || Config.layoutMode === "dashboard")
               ? Quickshell.screens : []
        ZenoBar.Bar {}
    }
}
