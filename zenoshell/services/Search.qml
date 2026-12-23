pragma Singleton
import QtQuick
import Quickshell
import "." as Services

// StrawHat keeps ZenoShell's result contract and keyboard behavior while
// limiting results to desktop entries supported by this configuration.
Singleton {
    function setQuery(_query) {}

    function compute(query, sector) {
        return Services.Apps.filter(query, sector)
    }

    function run(item) {
        if (!item || item.entry === undefined) return false
        Services.Apps.launch(item)
        return true
    }

    function hint(query, sector) {
        if (query.trim() !== "") return "No applications found"
        if (sector === "Favorites") return "No favorites yet: press Ctrl+F or right-click an app"
        if (sector === "Recent") return "No recent apps: open one from the launcher"
        return "No applications found"
    }
}
