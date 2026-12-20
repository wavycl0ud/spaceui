# SpaceUI

## Getting started

Load SpaceUI with:

```lua
loadstring(game:HttpGet("https://spaceui.spaceui.workers.dev/loader.lua"))()
```

The library is then available as `getgenv().SpaceUI`.

## Create a window and tab

```lua
local SpaceUI = getgenv().SpaceUI

local window = SpaceUI.new({
    title = "My UI"
})

local mainTab = window:tab("Main", "house")
local mainSection = mainTab:section("Actions")
```

## Add a button

```lua
mainSection:button("Click me", {
    icon = "zap",
    primary = true,
    callback = function()
        window:notify("Button clicked!", "success")
    end
})
```

## Add another tab

```lua
local settingsTab = window:tab("Settings", "gear")
local settingsSection = settingsTab:section("Options")
```

Add controls to a section using methods such as `button`, `toggle`, and `slider`.
