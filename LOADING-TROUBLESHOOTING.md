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
