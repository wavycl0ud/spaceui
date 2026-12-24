# SpaceUI

A custom Roblox UI library with tabs, sections, controls, notifications, appearance settings and configuration helpers.

## Quick start

```lua
loadstring(game:HttpGet("https://spaceui.spaceui.workers.dev/loader.lua"))()
local SpaceUI = (getgenv and getgenv().SpaceUI) or _G.SpaceUI

local window = SpaceUI.new({
    title = "My UI",
    noTutorial = true,
})

local mainTab = window:tab("Main", "house")
local actions = mainTab:section("Actions")

actions:button("Say hello", {
    icon = "hand",
    primary = true,
    callback = function()
        window:notify("Hello from SpaceUI!", "success")
    end,
})

actions:toggle("Example toggle", {
    default = false,
    callback = function(enabled)
        print("Toggle:", enabled)
    end,
})

actions:slider("Speed", "gauge", 0, 100, 50, function(value)
    print("Speed:", value)
end)

local settingsTab = window:tab("Settings", "gear")
settingsTab:section("About"):paragraph("Built with SpaceUI.")
```

## Documentation

- [Full API reference](API.md) — constructor options, documented controls, dropdown updates, notifications, banners, return values and window/config methods.
- [Custom banner guide](BANNER-GUIDE.md) — short steps for adding a local image banner.
- [Correct vs incorrect usage guide](USAGE-GUIDE.md) — practical examples of common API mistakes and safer alternatives.
- [Loading troubleshooting](LOADING-TROUBLESHOOTING.md) — startup anti-patterns, optional setup that can block UI creation, and safer error handling.
- [Development roadmap](ROADMAP.md) — what already exists and what still needs implementation.
- [Feature test script](examples/SpaceUI-Feature-Test.lua) — creates a multi-tab test UI and exercises the public controls/API.

## Current release

SpaceUI 1.3.0 is served through the [stable loader](https://spaceui.spaceui.workers.dev/loader.lua). The [encrypted release payload](https://spaceui.spaceui.workers.dev/release.bin) and [version information](https://spaceui.spaceui.workers.dev/version.json) are also available.

## Notes

- SpaceUI is designed for supported Roblox executor environments. It is not currently documented as a Roblox Studio plugin or ordinary ModuleScript.
- Saving configs between sessions depends on executor file-system functions. Without them, configs are only kept in memory.
- This repository documents the public API; it does not contain the private implementation source.
- Examples are based on the current source audit. Test on your target executor before relying on an API in a production script.
