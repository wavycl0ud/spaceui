# SpaceUI API reference

This page documents the public methods found in the current SpaceUI source. It intentionally does not describe planned controls as if they already exist.

## Install

```lua
loadstring(game:HttpGet("https://spaceui.spaceui.workers.dev/loader.lua"))()
local SpaceUI = (getgenv and getgenv().SpaceUI) or _G.SpaceUI
```

The loader and library are intended for Roblox executor environments. This is not a normal Roblox Studio plugin or a ModuleScript installation.

## Create a window

```lua
local window = SpaceUI.new({
    title = "My UI",
    startHidden = false,
    includeHome = false,
    noTutorial = true,
    size = UDim2.fromOffset(900, 620),
    position = UDim2.new(0.5, 0, 0.5, 0),
    accent = 1,
    textBoost = 2,
    userScale = 1.0,
    toggleKey = Enum.KeyCode.RightShift,
})
```

Recognised options in the current source:

| Option | Purpose |
| --- | --- |
| `title` | Window title. |
| `startHidden` | Start with the window hidden. |
| `includeHome` | Include the built-in Home tab; defaults to enabled. |
| `noTutorial` | Skip the opening toggle-button tutorial. |
| `size` | Window size as a Roblox `UDim2`. |
| `position` | Window position as a Roblox `UDim2`. |
| `logoImageId` | Optional numeric Roblox image asset ID. |
| `logoFile` | Optional local logo filename. |
| `accent` | Accent selection/index accepted by `SpaceUI.setAccent`. |
| `bannerFile` | Local banner filename. |
| `bannerAnim` | Banner animation configuration passed to the banner setter. |
| `textBoost` | Text-size adjustment. |
| `userScale` | UI scale multiplier. |
| `toggleKey` | Keyboard key used to show/hide the window; defaults to `Enum.KeyCode.RightShift`. Set to `false` to disable. |

The old webhook/reporting option is not supported in the current release. SpaceUI does not automatically transmit feedback, crash reports, player identifiers or game-session details.

Tabs and sections can be removed after creation:

```lua
section:destroy()
tab:destroy()
tab:setOrder(2)
```

Destroying a selected tab automatically selects another remaining tab when available.

## Tabs and sections

```lua
local mainTab = window:tab("Main", "house")
local actions = mainTab:section("Actions")

local settingsTab = window:tab("Settings", "gear")
local settings = settingsTab:section("Preferences")
```

You can also create a tab and its first section together:

```lua
local tab, section = window:quickTab("Tools", "wrench", "Actions")
```

Select an existing tab with:

```lua
mainTab:select()
```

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

The options-table form supports `icon`, `primary`, `height` and `callback`. The returned object has `frame`, `setText(text)` and `destroy()`.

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

The returned object has `frame`, `get()`, `set(value)` and `destroy()`.

### Slider

```lua
local slider = actions:slider("Speed", "gauge", 0, 100, 50, function(value)
    print("Speed:", value)
end)
```

Arguments: `text, icon, minimum, maximum, default, callback`. The returned object has `frame`, `get()`, `set(value)` and `destroy()`.

### Dropdown

```lua
local dropdown = actions:dropdown("Mode", "list", {
    { label = "Normal", value = "normal" },
    { label = "Fast", value = "fast" },
}, "normal", function(value, option)
    print("Selected:", value)
end)
```

Options can be strings or tables containing `label` and `value`. The returned object has `frame`, `get()`, `set(value)` and `destroy()`.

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

The callback receives an array of selected values after the user presses Done. The returned object has `frame`, `get()`, `set(values)`, `destroy()` and `setVisible(boolean)`.

### Keybind

```lua
local bind = actions:keybind("Toggle feature", Enum.KeyCode.G, function(key)
    print("Pressed:", key.Name)
end)
```

Tap/click the key field and press a keyboard key to assign it. The callback runs when the assigned key is pressed. Click/tap the key field and press a keyboard key to assign it. On touch-only devices, the keybind can still be displayed but requires a connected keyboard to assign/use a physical key.

### Text input

```lua
local input = settings:input("Player name", "Enter a name", function(value, enterPressed)
    print(value, enterPressed)
end, {
    default = "",
})
```

The callback runs when focus is lost. The returned object has `frame`, `get()`, `set(value)` and `destroy()`.

### Label, paragraph and divider

```lua
local label = settings:label("Status: ready", { size = 14 })
local paragraph = settings:paragraph("A longer description goes here.", { size = 14 })
local divider = settings:divider()
```

Labels and paragraphs return `frame`, `setText(text)` and `destroy()`. Dividers return `frame` and `destroy()`.

### Accent colour picker

```lua
settings:colorPicker("Accent color", function(index, accentInfo)
    print("Accent selected:", index, accentInfo.name)
end)
```

The current picker uses the library's built-in accent choices.

## Keyboard controls

By default, press **Right Shift** to show or hide the window. Press **Escape** to hide it. Keyboard shortcuts are ignored while a text box is focused or when Roblox marks the input as already processed (for example, chat input).

Choose a different key when creating the window:

```lua
local window = SpaceUI.new({
    title = "My UI",
    toggleKey = Enum.KeyCode.Insert,
})
```

Change the key later, or disable the shortcut:

```lua
window:setToggleKey(Enum.KeyCode.Home)
window:setToggleKey("RightControl") -- key names are also accepted
window:setToggleKey(false) -- disable the keyboard toggle

local currentKey = window:getToggleKey()
```

The mouse/touch toggle button remains available even when the keyboard shortcut is disabled. `setToggleKey` returns `true` when the value is accepted and `false` for an invalid key.

## Dialogs and control management

```lua
window:confirm("Delete config?", "This cannot be undone.", function()
    SpaceUI.deleteConfig("old-config")
end, function()
    print("Cancelled")
end)
```

`window:confirm(title, message, onConfirm, onCancel)` displays an in-window confirmation popup. Tapping outside or Cancel invokes `onCancel`; Confirm invokes `onConfirm`.

Control visibility, enabled state and ordering can be changed without destroying the control:

```lua
window:setControlVisible(button, false)
window:setControlEnabled(button, false)
window:setControlOrder(button, 2)
```

These methods accept a control return object (or its GuiObject `frame`). `setControlVisible` and `setControlEnabled` return `true` when the target is valid.

## Window methods

| Method | Description |
| --- | --- |
| `window:notify(message, kind)` | Sends a Roblox notification. Kinds used by the library include `info`, `success`, `warn` and `error`. |
| `window:show()` | Shows the window. |
| `window:hide()` | Hides the window. |
| `window:toggle()` | Toggles visibility. |
| `window:setToggleKey(key)` | Changes or disables the keyboard toggle key. |
| `window:getToggleKey()` | Returns the current `Enum.KeyCode`, or `nil` if disabled. |
| `window:confirm(title, message, onConfirm, onCancel)` | Opens a confirmation dialog. |
| `window:setControlVisible(control, visible)` | Shows or hides a control. |
| `window:setControlEnabled(control, enabled)` | Enables or disables descendant buttons. |
| `window:setControlOrder(control, order)` | Changes a control frame's layout order. |
| `window:setControlText(control, text)` | Updates the first text label inside a control. |
| `window:setControlValue(control, value)` | Calls a control's existing `set(value)` method. |
| `window:destroy()` | Disconnects tracked window connections and removes its UI. |
| `window:attachToTopMenu(label)` | Adds a SpaceUI entry to the supported Roblox top-menu area. |
| `window:addBuiltInSettingsAndConfigs()` | Adds the library's built-in Settings and Configs tab. |

## Config import/export and validation

```lua
local json, err = SpaceUI.exportConfig() -- exports current settings as versioned JSON
if json then
    print(json)
end

local ok, reason = SpaceUI.importConfig(json, "backup") -- optionally save under a name
if not ok then warn(reason) end

local valid, validationError = SpaceUI.validateConfigSnapshot(snapshot)
```

New snapshots use schema version 2. Older unversioned snapshots are treated as version 1 for backward compatibility. Invalid values and unsupported versions are rejected before applying settings. `SpaceUI.getCapabilities()` reports which executor file/HTTP/compilation functions are available.

## Global configuration methods

The source exposes these methods on `SpaceUI`:

- `SpaceUI.saveConfig(name)`
- `SpaceUI.loadConfig(name)`
- `SpaceUI.deleteConfig(name)`
- `SpaceUI.listConfigs()`
- `SpaceUI.getConfigSnapshot()`
- `SpaceUI.applyConfigSnapshot(table)`
- `SpaceUI.validateConfigSnapshot(table)`
- `SpaceUI.exportConfig(name?)` / `SpaceUI.importConfig(json, saveName?)`
- `SpaceUI.getCapabilities()`
- `SpaceUI.setAccent(index)` / `SpaceUI.getAccent()`
- `SpaceUI.setButtonHeight(px)` / `SpaceUI.getButtonHeight()`
- `SpaceUI.setTextBoost(px)` / `SpaceUI.getTextBoost()`
- `SpaceUI.setUserScale(scale)` / `SpaceUI.getUserScale()`
- `SpaceUI.setNotifications(enabled)` / `SpaceUI.getNotificationsEnabled()`
- `SpaceUI.setHaptics(enabled)` / `SpaceUI.getHapticsEnabled()`
- `SpaceUI.setBannerFile(filename)` / `SpaceUI.getBannerFile()`
- `SpaceUI.setBannerMotion(enabled)`
- `SpaceUI.selectBannerPreset(name)`
- `SpaceUI.listBannerFiles()`

Config persistence uses executor file functions when available. Without those functions, configs only remain in memory for the current session. File persistence is therefore executor-dependent.

## Important limitations

- The current source now includes a basic confirmation dialog, multi-select dropdown, key-assignment row, and window methods for control visibility/enabled state/order. It still does not include tab/section removal, gamepad navigation, or a complete control-update API.
- Keybind rows let users assign a key and notify the callback when it is assigned; scripts should bind the selected key with their own input listener.\n- The current source does not provide a Studio-safe installation path; it relies on executor-specific capabilities in several places.
- Some callbacks and UI operations are protected with `pcall`, but that is not a substitute for a full error-reporting system.
- This reference describes the current source snapshot, not a guarantee that every executor supports every feature.
