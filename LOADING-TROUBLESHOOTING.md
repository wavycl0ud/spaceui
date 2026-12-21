# Loading troubleshooting: what not to do

**Applies to:** SpaceUI 1.2.0  
**Purpose:** Explain why a script can fail before its SpaceUI window appears, and how to structure startup so optional features cannot prevent the UI from opening.

SpaceUI cannot display a window until execution reaches `SpaceUI.new()`. Code placed before that line is still capable of stopping the entire script. A script may therefore appear to have a SpaceUI problem even when the library loader itself is fine.

## 1. Do not run optional setup before creating the UI

### Avoid

```lua
-- Risky startup order: either operation can fail or yield forever.
local clientFolder = ReplicatedStorage:WaitForChild("Client")
local optionalModule = require(clientFolder:WaitForChild("OptionalModule"))

-- More setup and game-specific code...

local window = SpaceUI.new({ title = "My Script" })
```

If a folder never appears, `WaitForChild()` without a timeout can wait indefinitely. If `require()` throws an error, execution stops before the window is created.

### Prefer

```lua
-- Load SpaceUI and create the window first.
local window = SpaceUI.new({
    title = "My Script",
    noTutorial = true,
})

-- Optional integrations should be isolated from UI startup.
task.spawn(function()
    local folder = ReplicatedStorage:WaitForChild("Client", 5)
    if not folder then
        warn("[MyScript] Optional Client folder not found; skipping integration")
        return
    end

    local module = folder:WaitForChild("OptionalModule", 5)
    if not module then
        warn("[MyScript] Optional module not found; skipping integration")
        return
    end

    local ok, result = pcall(require, module)
    if not ok then
        warn("[MyScript] Optional module failed: " .. tostring(result))
        return
    end

    -- Use result only after checking that it has the shape you expect.
end)
```

The example is a startup-structure pattern. Replace `OptionalModule` with a module your own experience legitimately provides.

## 2. Do not assume optional executor functions always exist

### Avoid

```lua
-- Risky: an unavailable function or a runtime error stops the script.
local oldFunction = someExecutorHook(target, callback)
```

### Prefer

```lua
local available = type(someOptionalFunction) == "function"
if not available then
    warn("[MyScript] Optional capability unavailable; feature disabled")
else
    local ok, result = pcall(function()
        return someOptionalFunction()
    end)

    if not ok then
        warn("[MyScript] Optional capability failed: " .. tostring(result))
    end
end
```

Do not make the UI depend on optional executor APIs. Check capabilities before using them, handle failures, and disable only the feature that needs the missing capability.

## 3. Do not hide the first startup error

### Avoid

```lua
pcall(function()
    -- Entire script, including UI creation and every optional feature.
end)
```

A single large `pcall` can hide where startup failed if its returned error is ignored.

### Prefer

```lua
local ok, err = pcall(function()
    -- One specific startup operation.
    window:notify("Optional feature initialized", "success")
end)

if not ok then
    warn("[MyScript] That operation failed: " .. tostring(err))
end
```

Protect individual operations that may fail, and always print or display the returned error.

## 4. Use this startup order

1. Fetch and execute the SpaceUI loader.
2. Check that the SpaceUI table and `SpaceUI.new` exist.
3. Create the window.
4. Add the built-in Settings tab once, if wanted.
5. Create tabs, sections and controls.
6. Start optional game-specific integrations in separate tasks.
7. If an optional integration fails, report it and leave the UI running.

## 5. Quick diagnosis

| Symptom | Likely place to inspect |
|---|---|
| No SpaceUI window and no loader error | Code that runs before `SpaceUI.new()` |
| Script stops while waiting for a folder | `WaitForChild()` without a timeout |
| Error mentioning a nil value or missing function | Optional executor capability or misspelled API |
| Window appears, then one feature fails | That feature's callback or optional integration |
| Loader fetch or compilation fails | Executor HTTP/loadstring support, network response, or loader error |

## Important

This guide does not claim that every executor supports every optional function. It also does not establish that a game exposes a particular folder, module, remote, or attribute. Inspect the actual error and the target environment rather than assuming a game-specific path exists.

For SpaceUI's documented methods, see [API.md](API.md). For general correct/incorrect API examples, see [USAGE-GUIDE.md](USAGE-GUIDE.md).


---

## 6. Do not mix up `:` and `.` when calling methods

Lua uses both forms, but they are not interchangeable for methods that expect the object as their first argument.

### Avoid

```lua
-- If tab is an object with a method, this may omit the self argument.
local section = tab.section("Main")
```

### Prefer

```lua
local section = tab:section("Main")
```

Use the method syntax shown in the SpaceUI API examples. A colon call passes the object automatically; a dot call does not.

## 7. Do not create the same built-in Settings tab repeatedly

### Avoid

```lua
window:addBuiltInSettingsAndConfigs()
window:addBuiltInSettingsAndConfigs()
```

Adding the built-in Settings/config interface more than once can create duplicate UI or unexpected behaviour.

### Prefer

```lua
window:addBuiltInSettingsAndConfigs() -- once for this window
```

If you create a completely new window, add its built-in Settings interface once to that new window if needed.

## 8. Do not assume the loader returns the library table

A loader can publish the library into the executor environment without returning the table from the loader call. Do not rely only on the return value.

### Safer pattern

```lua
local ok, err = pcall(function()
    loadstring(game:HttpGet("https://spaceui.spaceui.workers.dev/loader.lua"))()
end)

if not ok then
    warn("[MyScript] SpaceUI loader failed: " .. tostring(err))
    return
end

local environment = (getgenv and getgenv()) or _G
local SpaceUI = environment.SpaceUI or _G.SpaceUI

if type(SpaceUI) ~= "table" or type(SpaceUI.new) ~= "function" then
    warn("[MyScript] SpaceUI did not initialize correctly")
    return
end
```

This separates loader execution from checking where the library was published.

## 9. Do not guess API names or copy methods from another UI library

Different UI libraries often use different names and argument formats. A method called `CreateButton` in another library does not automatically exist in SpaceUI.

Before using a method:
1. Check [API.md](API.md).
2. Copy the matching SpaceUI example.
3. Confirm the argument order and whether the method uses a callback table or positional arguments.
4. Test one control before adding many more.

If a method is not in the documented API, do not assume it exists.

## 10. Do not pass the wrong kind of value to a control

A common beginner mistake is copying an example but changing a value into a different type.

Examples of mismatches:
- Passing text where a number is expected.
- Passing a number where a boolean is expected.
- Passing a callback where an options table is expected.
- Passing a list of dropdown choices in the wrong argument position.

Keep values in the type and order shown in the API reference. When a control behaves strangely, temporarily print the value and its type:

```lua
print("Value:", value, "Type:", typeof(value))
```

For ordinary Lua values, `type(value)` is also useful.

## 11. Do not make slider defaults fall outside the slider range

### Avoid

```lua
-- The default is outside the minimum/maximum range.
section:slider("Volume", "volume-2", 0, 100, 150, function(value)
    print(value)
end)
```

### Prefer

```lua
section:slider("Volume", "volume-2", 0, 100, 50, function(value)
    print(value)
end)
```

Choose a default that is within the minimum and maximum. Also make sure the callback handles the numeric value it receives.

## 12. Do not assume a callback runs only once

Buttons, toggles, sliders, and other controls can invoke callbacks repeatedly as the user interacts with them.

### Avoid

```lua
section:toggle("Example", {
    default = false,
    callback = function(enabled)
        -- Repeatedly creates a new connection every time the toggle changes.
        RunService.Heartbeat:Connect(function()
            if enabled then
                print("Running")
            end
        end)
    end,
})
```

### Prefer

```lua
local connection

section:toggle("Example", {
    default = false,
    callback = function(enabled)
        if enabled then
            if not connection then
                connection = RunService.Heartbeat:Connect(function()
                    print("Running")
                end)
            end
        elseif connection then
            connection:Disconnect()
            connection = nil
        end
    end,
})
```

Create recurring connections only when needed, and disconnect them when the feature is turned off. Adapt the example to the event and behaviour your feature actually needs.

## 13. Do not let one callback error break the rest of your feature

A callback may fail because a variable is nil, a service is unavailable, or a game-specific object has disappeared.

### Prefer

```lua
callback = function(value)
    local ok, err = pcall(function()
        -- Your feature logic goes here.
    end)

    if not ok then
        warn("[MyScript] Feature callback failed: " .. tostring(err))
    end
end
```

Use this around the operation that may fail, not as a way to hide every error in the entire script.

## 14. Do not run endless loops directly during UI construction

### Avoid

```lua
local section = tab:section("Main")

while true do
    task.wait(1)
    print("Still running")
end

-- The code below is never reached.
section:button("Test", {
    callback = function()
        print("Clicked")
    end,
})
```

### Prefer

```lua
local section = tab:section("Main")

section:button("Start example task", {
    callback = function()
        task.spawn(function()
            while task.wait(1) do
                print("Background task running")
            end
        end)
    end,
})

section:button("Test", {
    callback = function()
        print("Clicked")
    end,
})
```

Background tasks still need a stop condition. Do not create a new permanent loop every time a user presses a button.

## 15. Do not assume game objects exist forever

A player can respawn, a character can be removed, and a game-specific object can be replaced.

### Avoid

```lua
local character = game.Players.LocalPlayer.Character
local humanoid = character.Humanoid

-- Much later, character may have been replaced.
print(humanoid.Health)
```

### Prefer

```lua
local player = game:GetService("Players").LocalPlayer

local function getCurrentHumanoid()
    local character = player.Character
    if not character then
        return nil
    end

    return character:FindFirstChildOfClass("Humanoid")
end

local humanoid = getCurrentHumanoid()
if humanoid then
    print(humanoid.Health)
else
    warn("[MyScript] Character or Humanoid is not available yet")
end
```

Re-check references after respawns or whenever the game can replace the object.

## 16. Do not assume executor file-system functions are available

Configuration persistence may depend on executor-provided file functions. A script should not crash just because those functions are missing.

- Check the documented config behaviour in [API.md](API.md).
- Test saving and loading in the executor you actually use.
- Handle unavailable file-system support clearly.
- Do not tell users that a config was saved unless the save operation succeeded.

Without file-system support, persistent configs may not survive a restart; in-memory settings are not the same as saved files.

## 17. Do not build the entire UI before checking a small example

When learning SpaceUI, start with one window, one tab, one section, and one control. Run it. Then add the next control.

A good test sequence is:
1. Can the loader initialize?
2. Can the window open?
3. Can one tab and section appear?
4. Does one button callback run?
5. Does one toggle callback run?
6. Do the remaining controls work individually?
7. Does the optional game integration work?

This makes it much easier to identify which new piece introduced the problem.

## 18. Do not confuse a SpaceUI error with a game/executor error

SpaceUI creates the interface; your callbacks and game integration are separate code.

If the window appears but a button does nothing, inspect the button callback first. If a game object is nil, inspect the game path and timing. If an executor function is missing, inspect executor compatibility. Do not immediately assume the UI library is broken.

When reporting a bug, include:
- The exact error text from the executor console.
- The SpaceUI version.
- The smallest code snippet that reproduces it.
- Whether the window appeared before the error.
- Which control or action caused it.

Remove private tokens, account information, and unrelated personal data before sharing logs.

## 19. Beginner pre-release checklist

Before sharing a script with other users, check:

- [ ] The loader runs and the library table is found.
- [ ] The window is created before optional integrations.
- [ ] Built-in Settings/config UI is added no more than once per window.
- [ ] Every method name and argument matches the SpaceUI API.
- [ ] Every callback receives and handles the expected value.
- [ ] Slider defaults are inside their ranges.
- [ ] Optional executor functions are checked before use.
- [ ] Game-specific objects are checked before indexing them.
- [ ] Background loops have a stop condition.
- [ ] Event connections are disconnected when no longer needed.
- [ ] Config saving is tested on the target executor.
- [ ] Errors are logged instead of silently swallowed.
- [ ] The script is tested one feature at a time.

**Remember:** these are general Lua/Luau and integration pitfalls, not proof that SpaceUI itself has a bug. For exact method signatures and supported options, the API reference remains the source of truth.
