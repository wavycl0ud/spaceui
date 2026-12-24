# SpaceUI API reference

Current public release: **1.2.0**. Use the stable Cloudflare loader URL shown below.

This page describes the current source in the private repository. Executor support varies; this is not a Roblox Studio plugin or a ModuleScript build.

**New to SpaceUI?** Read the [correct vs incorrect usage guide](USAGE-GUIDE.md) first for practical examples that help avoid common API mistakes.

## Install

```lua
loadstring(game:HttpGet("https://spaceui.spaceui.workers.dev/loader.lua"))()
local SpaceUI = (getgenv and getgenv().SpaceUI) or _G.SpaceUI
```

## Create a window

```lua
local window = SpaceUI.new({
    title = "My UI",
    startHidden = false,
    includeHome = true,
    noTutorial = true,
    size = UDim2.fromOffset(900, 620),
    position = UDim2.new(0.5, 0, 0.5, 0),
    logoImageId = nil,
    logoFile = "space_logo.png",
    accent = 1,
    bannerFile = "my-banner.png",
    bannerHeight = 140,
    textBoost = 2,
    userScale = 1.0,
    toggleKey = Enum.KeyCode.RightShift,
})
```

Options include `title`, `startHidden`, `includeHome`, `noTutorial`, `size`, `position`, `logoImageId`, `logoFile`, `accent`, `bannerFile`, `bannerAnim`, `bannerHeight`, `textBoost`, `userScale`, and `toggleKey`. The default toggle key is Right Shift; set `toggleKey = false` to disable the keyboard shortcut. Escape hides the window.

The library creates a floating toggle button. It does not automatically insert an entry into Roblox's Friends/chat menu. The optional `window:attachToTopMenu(label)` method remains available if a script explicitly calls it.

## Tabs and sections

```lua
local tab = window:tab("Main", "house")
local actions = tab:section("Actions")
local settingsTab, settings = window:quickTab("Settings", "gear", "Preferences")

tab:select()
tab:setOrder(2)
settings:destroy()
tab:destroy()
```

Destroying the selected tab selects another remaining tab when available. `section:destroy()` removes that section; `tab:destroy()` removes the tab and its page.

## Controls

### Button

```lua
local button = actions:button("Run", {
    icon = "zap",
    primary = true,
    height = 48,
    callback = function()
        window:notify("Action complete", "success")
    end,
})
```

### Toggle

```lua
local toggle = actions:toggle("Enabled", {
    icon = "check",
    default = false,
    callback = function(enabled)
        print("Enabled:", enabled)
    end,
})
```

### Slider

```lua
local speed = actions:slider("Speed", "gauge", 0, 100, 50, function(value)
    print("Speed:", value)
end)
```

### Dropdown

```lua
local mode = actions:dropdown("Mode", "list", {
    { label = "Normal", value = "normal" },
    { label = "Fast", value = "fast" },
}, "normal", function(value, option)
    print("Selected:", value)
end)
```

Options may be strings or tables with `label` and `value`. For table options, the player sees `label`, while your callback and `:get()` receive `value`.

```lua
local mode = actions:dropdown("Mode", "list", {
    { label = "Safe / recommended", value = "safe" },
    { label = "Fast", value = "fast" },
    { label = "Experimental", value = "experimental" },
}, "safe", function(value, option)
    print("Stored value:", value)
    print("Chosen label:", option and option.label)
end)

print(mode:get()) -- "safe"
mode:set("fast")
local currentOptions = mode:getOptions()

mode:setOptions({
    { label = "Safe mode", value = "safe" },
    { label = "Performance mode", value = "performance" },
}, "safe")
```

- `:get()` returns the selected value.
- `:set(value)` changes the selected value.
- `:getOptions()` returns a shallow copy of the current options array.
- `:setOptions(newOptions, newDefault?)` replaces the choices. If the old selection still exists it is preserved; otherwise the valid `newDefault`, first option, or `nil` is selected. It returns `true` on success or `false, reason` if the argument is invalid.
- Each option value should be unique. Use a stable `value` even if you later change the visible `label`.

### Multi-select dropdown

```lua
local modes = actions:multiDropdown("Modes", "list", {
    { label = "Normal", value = "normal" },
    { label = "Fast", value = "fast" },
    { label = "Safe", value = "safe" },
}, { "normal" }, function(values)
    print(table.concat(values, ", "))
end)
```

The callback receives the selected values after Done is pressed.

### Keybind

```lua
local bind = actions:keybind("Toggle feature", Enum.KeyCode.G, function(key)
    print("Pressed:", key.Name)
end)
```

Tap/click the key field, then press a keyboard key to assign it. The callback runs when that key is pressed. A physical keyboard is required to capture and use a keybind; touch-only devices can display the control but cannot assign a physical key.

### Text input, label, paragraph and divider

```lua
local input = settings:input("Player name", "Enter a name", function(value, enterPressed)
    print(value, enterPressed)
end, { default = "" })

local label = settings:label("Status: ready", { size = 14 })
local paragraph = settings:paragraph("A longer description.", { size = 14 })
local divider = settings:divider()
```

Controls that expose a return object provide a `frame` and their supported `get()`, `set(value)`, `setText(text)`, or `destroy()` methods. Exact methods vary by control type.

## Control return objects and callback contracts

Every control factory returns a small control object unless noted otherwise. The `frame` field is the control's root GuiObject and can be passed to the window control-management methods. The `:destroy()` method removes that control's UI. Do not assume that every control has the same methods.

| Control | Return-object methods | Callback arguments and timing |
|---|---|---|
| Button | `frame`, `:setText(text)`, `:destroy()` | No arguments; runs when activated. |
| Toggle | `frame`, `:get()`, `:set(boolean)`, `:destroy()` | `callback(enabled)`; runs after user activation. Programmatic `:set()` does **not** call it. |
| Slider | `frame`, `:get()`, `:set(number)`, `:destroy()` | `callback(value)`; runs as the user changes the slider. Programmatic `:set()` does **not** call it. |
| Dropdown | `frame`, `:get()`, `:set(value)`, `:getOptions()`, `:setOptions(options, default?)`, `:destroy()` | `callback(value, option)`; runs when a choice is made by the user or when `:set()` selects a matching option. `:setOptions()` does **not** call it. |
| Multi-select dropdown | `frame`, `:get()`, `:set(values)`, `:destroy()` | `callback(values)`; runs when the user presses **Done**, with an array of selected values. |
| Keybind | `frame`, `:get()`, `:set(Enum.KeyCode)`, `:setVisible(boolean)`, `:destroy()` | `callback(keyCode)`; runs when the assigned key is pressed. |
| Text input | `frame`, `:get()`, `:set(value)`, `:destroy()` | `callback(text, enterPressed)`; runs when focus is lost. The second argument indicates whether Enter was pressed. |
| Label / paragraph | `frame`, `:setText(text)`, `:destroy()` | No callback. |
| Divider | `frame`, `:destroy()` | No callback. |
| Color picker | `frame`, `:destroy()` | `callback(index, accentInfo)`; runs when the user selects a preset swatch. The factory does not return `:get()` or `:set()` methods. |

### Important programmatic-update behaviour

- **Toggle:** `:set(value)` updates the visual state but does not invoke the toggle callback.
- **Slider:** `:set(value)` updates the displayed value and knob but does not invoke the slider callback.
- **Dropdown:** `:set(value)` invokes the callback only when the value matches an available option. A non-matching value is still stored/displayed as text but does not invoke the callback. Prefer setting a value that exists in `:getOptions()`.
- **Dropdown options:** `:setOptions()` preserves the current selection if possible; otherwise it selects the valid requested default, the first new option, or `nil`. It does not invoke the selection callback.
- **Multi-select dropdown:** `:set(values)` updates selection and summary text without invoking the callback. The callback is user-commit-only (Done button).
- **Keybind:** `:set(value)` accepts an `Enum.KeyCode` item. It does not invoke the keybind callback.
- **Input:** `:set(value)` updates the text field without invoking the callback; the callback runs on focus loss.
- **Button, label, paragraph, divider and color picker:** these do not expose a general value getter/setter pair.

### Example: use the returned control objects

```lua
local enabled = actions:toggle("Enabled", {
    default = false,
    callback = function(value)
        print("User changed Enabled:", value)
    end,
})

local amount = actions:slider("Amount", "gauge", 0, 100, 25, function(value)
    print("User selected:", value)
end)

-- Read current values.
print(enabled:get(), amount:get())

-- Update visuals/state without firing their callbacks.
enabled:set(true)
amount:set(50)

-- Remove one control when it is no longer needed.
-- enabled:destroy()
```

The window-level `setControlVisible`, `setControlEnabled`, `setControlOrder`, `setControlText`, and `setControlValue` methods return `true` when the supplied control object/frame is accepted and `false` otherwise. Their exact effect depends on the control type; use the control's own documented methods for value reads and type-specific updates.

## Appearance and banner customisation

Built-in Settings includes Notifications, Haptics, Black Hole Loading, Button size, Text boost, UI scale, Accent color, and Banner controls. Banner controls are collapsed behind **Customize** so the settings page stays compact. The **How to** button opens the four-step local-image guide.

### Add a custom banner

1. Download an image in PNG, JPG/JPEG, GIF, WEBP or BMP format.
2. Open the executor file manager/workspace and find or create `SpaceUI_Configs`.
3. Put the image file directly inside that folder.
4. In SpaceUI Settings → Banner → Customize, open **Config file** and select the image.

The executor must provide the required file-system functions and `getcustomasset`. If the image does not appear, check those capabilities and confirm the file is directly inside `SpaceUI_Configs`. GIF conversion has additional limits described below.

```lua
SpaceUI.setBannerFile("my-banner.png")
print(SpaceUI.getBannerFile())
SpaceUI.setBannerHeight(150) -- clamped to 90–200
print(SpaceUI.getBannerHeight())
SpaceUI.setBannerMotion(false) -- pauses GIF playback after its first frame
SpaceUI.selectBannerPreset("Black Hole", true)
local availableFiles = SpaceUI.listBannerFiles()
```

There is no public `getBannerMotion()` method in the current source. Do not assume one exists.

- **Adding Settings:** `SpaceUI.new()` does not automatically add the built-in Settings and Configs tab. Call `window:addBuiltInSettingsAndConfigs()` once per window if you want it.
- **Banner height:** Settings → Banner → Banner height. The slider adjusts the preview and Home banner together, from 90 to 200 px (default 116 px).
- **Persistence:** Banner height is saved in automatic settings and named config snapshots.
- **Banner motion:** The switch controls animated banner motion. When motion is off, animated GIF playback pauses after the first displayed frame.
- **GIFs:** The customizer can convert a local GIF in `SpaceUI_Configs` into PNG frame assets. `SpaceUI.convertGifFile(filename)` requires executor file functions and `getcustomasset`; GIF files are limited to 3 MB and decoding is capped at 40 frames. Actual playback depends on the executor's custom-asset support.

```lua
SpaceUI.setBannerHeight(150)
local height = SpaceUI.getBannerHeight()

SpaceUI.setBannerMotion(false)
SpaceUI.setLoadingAnimationEnabled(true)
local enabled = SpaceUI.getLoadingAnimationEnabled()
```

The built-in accent picker uses SpaceUI's preset accent colours. The selected colour is visually emphasised.

## Keyboard shortcut

```lua
window:setToggleKey(Enum.KeyCode.Insert)
window:setToggleKey("RightControl")
window:setToggleKey(false) -- disable keyboard shortcut

local currentKey = window:getToggleKey()
```

The mouse/touch toggle button remains available when the keyboard shortcut is disabled. Keyboard shortcuts are ignored while a text box is focused or when Roblox marks the input as already processed.

## Dialogs and control management

```lua
window:confirm("Delete config?", "This cannot be undone.", function()
    SpaceUI.deleteConfig("old-config")
end, function()
    print("Cancelled")
end)

window:setControlVisible(button, false)
window:setControlEnabled(button, false)
window:setControlOrder(button, 2)
window:setControlText(button, "Updated")
window:setControlValue(toggle, true)
```

The control-management methods accept a control return object or its GuiObject `frame`. They return a boolean indicating whether the target was accepted.

## Loading animation

```lua
window:withLoading("Loading data", function(setProgress)
    setProgress(0.25)
    -- Perform a substantial load here.
    setProgress(0.75)
    -- Finish the load.
end)
```

The callback receives `setProgress(value)`; values from 0 to 1 or 0 to 100 are accepted. The black-hole loading animation can be disabled in Settings. Use this for substantial loading tasks, not quick button actions.

## Notifications

Use `window:notify(message, kind, duration?)` to show a notification. Supported kinds are `"info"`, `"success"`, `"warn"` (or `"warning"`) and `"error"`. Duration defaults to 5 seconds and is clamped to 2–15 seconds.

```lua
window:notify("Settings saved", "success")
window:notify("A feature is unavailable", "warn", 7)
window:notify("Could not load the image", "error", 8)
window:notify("Loading your profile...", "info", 4)
```

Notifications can be disabled in built-in Settings or through `SpaceUI.setNotifications(false)`. Read the state with `SpaceUI.getNotificationsEnabled()`.

## Getter and setter pattern

| Setting | Set | Get |
|---|---|---|
| Banner file | `setBannerFile(file)` | `getBannerFile()` |
| Banner height | `setBannerHeight(height)` | `getBannerHeight()` |
| Notifications | `setNotifications(on)` | `getNotificationsEnabled()` |
| Haptics | `setHaptics(on)` | `getHapticsEnabled()` |
| Loading animation | `setLoadingAnimationEnabled(on)` | `getLoadingAnimationEnabled()` |
| Accent | `setAccent(value)` | `getAccent()` |
| Button size | `setButtonHeight(value)` | `getButtonHeight()` |
| Text boost | `setTextBoost(value)` | `getTextBoost()` |
| UI scale | `setUserScale(value)` | `getUserScale()` |

Check the method list before assuming a matching getter exists. Banner motion currently has a setter but no public getter.

## Window methods

- `window:notify(message, kind)`
- `window:show()`, `window:hide()`, `window:toggle()`
- `window:setToggleKey(key)`, `window:getToggleKey()`
- `window:confirm(title, message, onConfirm, onCancel)`
- `window:setControlVisible(control, visible)`
- `window:setControlEnabled(control, enabled)`
- `window:setControlOrder(control, order)`
- `window:setControlText(control, text)`
- `window:setControlValue(control, value)`
- `window:withLoading(title, callback)`
- `window:destroy()`
- `window:attachToTopMenu(label)` (explicit opt-in)
- `window:addBuiltInSettingsAndConfigs()`

## Configs and capability checks

```lua
local json, exportError = SpaceUI.exportConfig()
if json then
    local ok, importError = SpaceUI.importConfig(json, "backup")
    if not ok then warn(importError) end
end

local valid, reason = SpaceUI.validateConfigSnapshot(snapshot)
local capabilities = SpaceUI.getCapabilities()
```

New config snapshots use schema version 3. Import accepts the older version-2 export wrapper and legacy unversioned snapshots. Validation rejects unsupported versions and out-of-range values before applying settings.

Global config methods:

- `SpaceUI.saveConfig(name)`
- `SpaceUI.loadConfig(name)`
- `SpaceUI.deleteConfig(name)`
- `SpaceUI.listConfigs()`
- `SpaceUI.getConfigSnapshot()`
- `SpaceUI.applyConfigSnapshot(snapshot)`
- `SpaceUI.validateConfigSnapshot(snapshot)`
- `SpaceUI.exportConfig(name?)` / `SpaceUI.importConfig(json, saveName?)`
- `SpaceUI.getCapabilities()`

Other public state methods include `setAccent/getAccent`, `setButtonHeight/getButtonHeight`, `setTextBoost/getTextBoost`, `setUserScale/getUserScale`, `setNotifications/getNotificationsEnabled`, `setHaptics/getHapticsEnabled`, `setBannerFile/getBannerFile`, `setBannerHeight/getBannerHeight`, `setBannerMotion`, `setLoadingAnimationEnabled/getLoadingAnimationEnabled`, `selectBannerPreset`, `listBannerFiles`, and `convertGifFile`.

Executor file persistence requires the relevant file functions. Without them, named configs are only kept in memory for the current session. The library does not include the old hard-coded Discord webhook or automatic reporting path.

## Feature test script

Run [examples/SpaceUI-Feature-Test.lua](examples/SpaceUI-Feature-Test.lua) in a supported executor. It creates a multi-tab test window, exercises the controls, and provides buttons for the confirmation dialog, loading animation, notifications and programmatic API checks. Results are printed to the executor output. Keybind capture requires a physical keyboard; custom banner assets and persistent file features depend on executor capabilities.

## Current limitations

- This source is designed for executor environments and is not a Studio-safe ModuleScript build.
- Keybinds require a physical keyboard.
- Gamepad navigation is not implemented.
- Resizable windows and arbitrary user-defined theme/font systems are not implemented.
- Some capabilities vary by executor; `SpaceUI.getCapabilities()` reports the available file, HTTP and compilation functions.
- Source-level checks do not replace testing inside Roblox on each supported executor/device.
