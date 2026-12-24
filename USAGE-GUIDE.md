# SpaceUI usage guide: correct vs incorrect

**Applies to:** SpaceUI 1.2.0  
**Install:** [Stable loader](https://spaceui.spaceui.workers.dev/loader.lua)  
**Purpose:** Help script authors use the public SpaceUI API safely and avoid common mistakes.

SpaceUI is a **closed-source UI library**. This repository contains public documentation and examples only; it does not contain the private implementation.

> These examples are based on the documented 1.2.0 API. Executor capabilities differ, so test in the executor and device you intend to support. This is not a Roblox Studio ModuleScript.

---

## 1. Load the library before using it

### Correct

```lua
local LOADER_URL = "https://spaceui.spaceui.workers.dev/loader.lua"

local ok, result = pcall(function()
    local source = game:HttpGet(LOADER_URL)
    assert(type(source) == "string" and #source > 0, "SpaceUI loader returned no code")

    local loader, compileError = loadstring(source)
    assert(type(loader) == "function", compileError or "SpaceUI loader could not compile")

    return loader()
end)

if not ok then
    warn("[MyScript] SpaceUI failed to load: " .. tostring(result))
    return
end

local environment = (getgenv and getgenv()) or _G
local SpaceUI = (type(result) == "table" and result)
    or environment.SpaceUI
    or _G.SpaceUI

if type(SpaceUI) ~= "table" or type(SpaceUI.new) ~= "function" then
    warn("[MyScript] SpaceUI loaded, but its API was not found")
    return
end

local window = SpaceUI.new({
    title = "My Script",
    noTutorial = true,
})
```

### Incorrect

```lua
-- Wrong: SpaceUI is used before the loader has run.
local window = SpaceUI.new({ title = "My Script" })

loadstring(game:HttpGet("https://spaceui.spaceui.workers.dev/loader.lua"))()
```

**Why it causes trouble:** the global may still be nil when the first line runs. Load first, check the result, and only then create a window.

---

## 2. Create tabs and sections in the right order

### Correct

```lua
local mainTab = window:tab("Main", "house")
local actions = mainTab:section("Actions")

actions:button("Run action", {
    callback = function()
        window:notify("Action ran!", "success")
    end,
})
```

### Incorrect

```lua
-- Wrong: actions has not been created.
actions:button("Run action", {
    callback = function()
        print("Hello")
    end,
})

local mainTab = window:tab("Main", "house")
local actions = mainTab:section("Actions")
```

**Rule:** create the window, then the tab, then the section, then add controls to that section.

---

## 3. Pass a callback function, not the result of a function

### Correct

```lua
local function saveSettings()
    print("Saving settings...")
end

actions:button("Save", {
    callback = function()
        saveSettings()
    end,
})
```

### Incorrect

```lua
-- Wrong: saveSettings() runs immediately while the UI is being built.
-- Its return value (often nil) is passed as the callback.
actions:button("Save", {
    callback = saveSettings(),
})
```

**Rule:** use `callback = function() ... end` when the action should happen after the user interacts with the control.

---

## 4. Keep callbacks safe and responsive

### Correct

```lua
actions:button("Fetch data", {
    callback = function()
        task.spawn(function()
            local ok, data = pcall(function()
                -- Put your own supported data request here.
                return "Example result"
            end)

            if ok then
                window:notify(tostring(data), "success")
            else
                warn("[MyScript] Fetch failed: " .. tostring(data))
                window:notify("The request failed. Check the output.", "warn")
            end
        end)
    end,
})
```

### Incorrect

```lua
-- Risky: long or yielding work runs directly inside the UI callback
-- with no error handling. It can make the interaction feel frozen.
actions:button("Fetch data", {
    callback = function()
        repeat
            task.wait()
        until someCondition
    end,
})
```

**Rule:** keep UI callbacks short. Run longer work in a task and protect operations that may fail with `pcall`. Do not create endless loops or unbounded background tasks from a button.

---

## 5. Use valid slider ranges and defaults

### Correct

```lua
actions:slider("Speed", "gauge", 0, 100, 50, function(value)
    print("Speed:", value)
end)
```

### Incorrect

```lua
-- Wrong: the minimum is greater than the maximum.
actions:slider("Speed", "gauge", 100, 0, 50, function(value)
    print("Speed:", value)
end)
```

**Rule:** pass the arguments in this order: label, icon, minimum, maximum, starting value, callback. Choose a sensible range and a starting value inside that range.

---

## 6. Make dropdown defaults match real options

### Correct

```lua
actions:dropdown("Mode", "list", {
    { label = "Normal", value = "normal" },
    { label = "Fast", value = "fast" },
    { label = "Safe", value = "safe" },
}, "normal", function(value, option)
    print("Selected mode:", value)
end)
```

### Incorrect

```lua
-- Wrong: "turbo" is not one of the supplied option values.
actions:dropdown("Mode", "list", {
    { label = "Normal", value = "normal" },
    { label = "Fast", value = "fast" },
}, "turbo", function(value)
    print(value)
end)
```

**Rule:** use unique option values and make the default one of those values. Options can be strings or tables containing `label` and `value`.

### Multi-select

```lua
actions:multiDropdown("Modes", "list", {
    { label = "Normal", value = "normal" },
    { label = "Fast", value = "fast" },
    { label = "Safe", value = "safe" },
}, { "normal" }, function(values)
    print(table.concat(values, ", "))
end)
```

The multi-select callback receives the selected values after the user presses **Done**. Do not treat that callback argument as a single string.

---

## 7. Read and update controls using their return objects

### Correct

```lua
local enabled = actions:toggle("Enabled", {
    default = false,
    callback = function(value)
        print("Enabled:", value)
    end,
})

print("Current value:", enabled:get())
enabled:set(true)
```

### Incorrect

```lua
-- Wrong: this variable is a control return object, not the boolean value.
local enabled = actions:toggle("Enabled", {
    default = false,
})

if enabled == true then
    print("Enabled")
end
```

**Rule:** use the control's documented methods, such as `:get()` and `:set(value)`, to read or change its value. Do not assume the control object itself is the selected value. Available methods vary by control type.

---

## 8. Add the built-in Settings and Configs tab only once

`SpaceUI.new()` creates the window shell; it does **not** automatically add the built-in Settings and Configs tab.

### Correct

```lua
local window = SpaceUI.new({
    title = "My Script",
    noTutorial = true,
})

window:addBuiltInSettingsAndConfigs()

local mainTab = window:tab("Main", "house")
local actions = mainTab:section("Actions")
```

### Incorrect

```lua
-- Wrong: repeatedly adding this creates duplicate Settings tabs and controls.
window:addBuiltInSettingsAndConfigs()
window:addBuiltInSettingsAndConfigs()
window:addBuiltInSettingsAndConfigs()
```

**Rule:** call `window:addBuiltInSettingsAndConfigs()` once per window if you want the library's built-in Settings and Configs tab. If you create your own Settings tab, do not add the built-in one as well unless you intentionally want both.

---

## 9. Use the loading animation for substantial work

### Correct

```lua
window:withLoading("Preparing data", function(setProgress)
    setProgress(0.2)

    -- Do a substantial preparation task here.
    task.wait(0.2)
    setProgress(0.7)

    -- Finish preparing the data.
    task.wait(0.2)
    setProgress(1)
end)
```

### Incorrect

```lua
-- Unnecessary: a tiny instant action does not need a full loading screen.
actions:button("Change a label", {
    callback = function()
        window:withLoading("Loading", function(setProgress)
            setProgress(1)
        end)
    end,
})
```

**Rule:** reserve `withLoading` for meaningful loading or initialization work. Progress values can be from 0 to 1 or 0 to 100. The Black Hole Loading setting can disable the animation.

---

## 10. Keep config operations checked

### Correct

```lua
local json, exportError = SpaceUI.exportConfig()
if not json then
    warn("Config export failed: " .. tostring(exportError))
    return
end

local ok, importError = SpaceUI.importConfig(json, "backup")
if not ok then
    warn("Config import failed: " .. tostring(importError))
end
```

### Incorrect

```lua
-- Risky: assumes export always succeeds and ignores import errors.
local json = SpaceUI.exportConfig()
SpaceUI.importConfig(json, "backup")
```

**Rule:** check return values and report errors. Persistent named configs require executor file-system support; without it, config data may only remain available in the current session.

---

## 11. Destroy what your script no longer needs

### Correct

```lua
-- When your script is finished with the whole window:
window:destroy()
```

### Incorrect

```lua
-- Wrong lifecycle: destroy the window and then keep trying to add controls to it.
window:destroy()

local tab = window:tab("Still using this")
```

**Rule:** after destroying a window, stop using that window and its controls. If you need another UI, create a new window.

---

## 12. Common mistakes checklist

- [ ] Load SpaceUI before calling `SpaceUI.new()`.
- [ ] Check that the loader and API table actually loaded.
- [ ] Create tabs and sections before adding controls.
- [ ] Pass callback functions, not the result of calling a function.
- [ ] Keep slider minimum, maximum and starting value sensible.
- [ ] Make dropdown defaults match an option value.
- [ ] Use control methods to read or change values.
- [ ] Add built-in Settings and Configs only once per window.
- [ ] Use the loading animation for substantial work, not instant actions.
- [ ] Check config import/export and other operations that can fail.
- [ ] Do not use a window after calling `:destroy()`.
- [ ] Check `SpaceUI.getCapabilities()` before relying on optional executor features.

## 13. Add a custom banner

### Correct

```lua
-- Put the image file in the executor file manager's SpaceUI_Configs folder.
-- Then select its filename in Settings > Banner > Customize > Config file.
SpaceUI.setBannerFile("my-banner.png")
print("Current banner:", SpaceUI.getBannerFile())
```

Supported extensions are PNG, JPG/JPEG, GIF, WEBP and BMP. The executor must expose the file-system functions SpaceUI checks and `getcustomasset`. GIF conversion additionally needs the relevant file APIs and has size/frame limits.

### Incorrect

```lua
-- Wrong: this is not a Roblox asset ID or a URL.
SpaceUI.setBannerFile("https://example.com/banner.png")

-- Wrong: the library expects a local filename in SpaceUI_Configs.
SpaceUI.setBannerFile("Downloads/banner.png")
```

**Rule:** download the image first, put it directly inside `SpaceUI_Configs`, then choose the filename from the Config file dropdown. The in-library **How to** guide shows the same steps.

## 14. Use notifications with a supported kind

### Correct

```lua
window:notify("Profile loaded", "success")
window:notify("Some options are unavailable", "warn", 7)
window:notify("Could not save settings", "error", 8)
```

### Incorrect

```lua
-- Wrong: "green" is not a notification kind.
window:notify("Saved", "green")
```

**Rule:** use `info`, `success`, `warn` / `warning`, or `error`. Duration defaults to 5 seconds and is limited to 2–15 seconds.

## 15. Read and replace dropdown options safely

### Correct

```lua
local mode = actions:dropdown("Mode", "list", {
    { label = "Safe", value = "safe" },
    { label = "Fast", value = "fast" },
}, "safe", function(value)
    print("Selected value:", value)
end)

print(mode:get())
local options = mode:getOptions()
mode:setOptions({
    { label = "Safe mode", value = "safe" },
    { label = "Performance", value = "performance" },
}, "safe")
```

### Incorrect

```lua
-- Wrong: this reads the control object as if it were the selected string.
if mode == "safe" then
    print("Safe mode")
end
```

**Rule:** use `:get()` to read the selected value. Use `:setOptions(newOptions, newDefault)` to replace choices; SpaceUI preserves the current value if it remains valid, otherwise it chooses the valid fallback.

## Related documentation

- [README / Quick start](README.md)
- [Full API reference](API.md)
- [Feature test script](examples/SpaceUI-Feature-Test.lua)
- [Development roadmap](ROADMAP.md)

If an example here behaves differently in your executor, report the SpaceUI version, executor, device, exact code and error message. Do not post private implementation code or account credentials.
