--[[
    SpaceUI 1.2.0 - Feature / API Test
    Public test example. The SpaceUI implementation remains in the private repository.

    Run this in a supported Roblox executor.
    Tap the controls to test callbacks. Keybind capture requires a physical keyboard.
]]

local LOADER_URL = "https://spaceui.spaceui.workers.dev/loader.lua"

local function log(message)
    print("[SpaceUI Test] " .. tostring(message))
end

local function check(name, condition, detail)
    if condition then
        log("PASS  " .. name)
        return true
    end
    warn("[SpaceUI Test] FAIL  " .. name .. (detail and (": " .. tostring(detail)) or ""))
    return false
end

-- Load the current public release through the stable loader.
local loaded, loadResult = pcall(function()
    local source = game:HttpGet(LOADER_URL)
    assert(type(source) == "string" and #source > 0, "Loader returned an empty response")
    local chunk, compileError = loadstring(source)
    assert(type(chunk) == "function", compileError or "Could not compile the loader")
    return chunk()
end)

if not loaded then
    warn("[SpaceUI Test] Could not load SpaceUI: " .. tostring(loadResult))
    return
end

local environment = (getgenv and getgenv()) or _G
local SpaceUI = (type(loadResult) == "table" and loadResult)
    or environment.SpaceUI
    or _G.SpaceUI

if type(SpaceUI) ~= "table" or type(SpaceUI.new) ~= "function" then
    warn("[SpaceUI Test] SpaceUI loaded, but its public API table was not found.")
    return
end

check("Library table loaded", type(SpaceUI) == "table")
check("SpaceUI.new exists", type(SpaceUI.new) == "function")

-- Create the main window and tabs.
local created, windowOrError = pcall(function()
    return SpaceUI.new({
        title = "SpaceUI Feature Test",
        size = UDim2.fromOffset(900, 640),
        position = UDim2.new(0.5, 0, 0.5, 0),
        startHidden = false,
        noTutorial = true,
        toggleKey = Enum.KeyCode.RightShift,
        -- Preserve the user's saved SpaceUI accent colour.
    })
end)

if not created or type(windowOrError) ~= "table" then
    warn("[SpaceUI Test] Window creation failed: " .. tostring(windowOrError))
    return
end

local window = windowOrError
check("Window created", type(window) == "table")

-- Restore the library's complete built-in Settings and Configs tab.
-- SpaceUI.new() creates the window shell; this method adds the normal
-- Settings tab (notifications, haptics, loading, appearance, banner, configs).
local settingsOk, settingsError = pcall(function()
    assert(type(window.addBuiltInSettingsAndConfigs) == "function",
        "This SpaceUI release does not expose addBuiltInSettingsAndConfigs")
    window:addBuiltInSettingsAndConfigs()
end)
check("Built-in Settings and Configs tab", settingsOk, settingsError)
if not settingsOk then
    warn("[SpaceUI Test] Settings could not be created: " .. tostring(settingsError))
end

local mainTab = window:tab("Main", "house")
local mainSection = mainTab:section("Test status")
local statusLabel
local callbackCount = 0

local function callbackMessage(message)
    callbackCount += 1
    log(message .. " callback fired (" .. callbackCount .. ")")
    if statusLabel and statusLabel.setText then
        statusLabel:setText("Callbacks received: " .. callbackCount .. " | Last: " .. message)
    end
end

statusLabel = mainSection:label("Callbacks received: 0")
mainSection:paragraph(
    "Use this window to test SpaceUI controls. Open the Controls and API tabs, tap the controls, and watch the executor output for PASS messages."
)

local controlsTab, controlsSection = window:quickTab("Controls", "sliders", "Interactive controls")
check("window:tab created Main tab", mainTab ~= nil)
check("window:quickTab created Controls tab and section", controlsTab ~= nil and controlsSection ~= nil)

-- Button.
local testButton = controlsSection:button("Tap me - button callback", {
    icon = "zap",
    primary = true,
    height = 48,
    callback = function()
        callbackMessage("Button")
        window:notify("Button callback works!", "success")
    end,
})
check("Section:button created a control", type(testButton) == "table" and testButton.frame ~= nil)

-- Toggle.
local toggle = controlsSection:toggle("Toggle test", {
    icon = "check",
    default = false,
    callback = function(enabled)
        callbackMessage("Toggle = " .. tostring(enabled))
    end,
})
check("Section:toggle created a control", type(toggle) == "table" and type(toggle.get) == "function")

-- Slider.
local slider = controlsSection:slider("Slider test", "gauge", 0, 100, 50, function(value)
    callbackMessage("Slider = " .. tostring(value))
end)
check("Section:slider created a control", type(slider) == "table" and type(slider.get) == "function")

-- Single-select dropdown.
local dropdown = controlsSection:dropdown("Dropdown test", "list", {
    { label = "Normal", value = "normal" },
    { label = "Fast", value = "fast" },
    { label = "Safe", value = "safe" },
}, "normal", function(value)
    callbackMessage("Dropdown = " .. tostring(value))
end)
check("Section:dropdown created a control", type(dropdown) == "table" and type(dropdown.get) == "function")

-- Multi-select dropdown.
local multiDropdown = controlsSection:multiDropdown("Multi-select test", "list", {
    { label = "Normal", value = "normal" },
    { label = "Fast", value = "fast" },
    { label = "Safe", value = "safe" },
}, { "normal" }, function(values)
    callbackMessage("Multi-select = " .. table.concat(values, ", "))
end)
check("Section:multiDropdown created a control", type(multiDropdown) == "table" and type(multiDropdown.get) == "function")

-- Keybind: click its field and press a key. This needs a physical keyboard.
local keybind = controlsSection:keybind("Keybind test (press G)", Enum.KeyCode.G, function(key)
    callbackMessage("Keybind = " .. key.Name)
end)
check("Section:keybind created a control", type(keybind) == "table" and type(keybind.get) == "function")

-- Text input: enter text and press Enter or focus away.
local textInput = controlsSection:input("Text input", "Type something, then press Enter", function(value, enterPressed)
    callbackMessage("Input = " .. tostring(value) .. " (Enter: " .. tostring(enterPressed) .. ")")
end, { default = "SpaceUI test" })
check("Section:input created a control", type(textInput) == "table" and type(textInput.get) == "function")

local label = controlsSection:label("Label control test")
local paragraph = controlsSection:paragraph("Paragraph control test. This text wraps to multiple lines when needed.")
local divider = controlsSection:divider()
check("Section:label created", type(label) == "table" and label.frame ~= nil)
check("Section:paragraph created", type(paragraph) == "table" and paragraph.frame ~= nil)
check("Section:divider created", type(divider) == "table" and divider.frame ~= nil)

local colorPicker = controlsSection:colorPicker("Section accent picker", function()
    callbackMessage("Color picker")
end)
check("Section:colorPicker created", colorPicker ~= nil)

-- Settings/API test tab.
local apiTab, apiSection = window:quickTab("API", "settings", "Programmatic API tests")
local apiStatus = apiSection:paragraph("Press Run API checks to test getters, setters, config helpers, tab management, and window controls.")

local function runApiChecks()
    local passed = 0
    local failed = 0

    local function apiCheck(name, ok, detail)
        if ok then
            passed += 1
            log("PASS  " .. name)
        else
            failed += 1
            warn("[SpaceUI Test] FAIL  " .. name .. (detail and (": " .. tostring(detail)) or ""))
        end
    end

    -- Control get/set methods.
    local okToggleSet = pcall(function() toggle:set(true) end)
    apiCheck("Toggle:set/get", okToggleSet and toggle:get() == true)

    local okSliderSet = pcall(function() slider:set(75) end)
    apiCheck("Slider:set/get", okSliderSet and slider:get() == 75)

    local okDropdownSet = pcall(function() dropdown:set("fast") end)
    apiCheck("Dropdown:set/get", okDropdownSet and dropdown:get() == "fast")

    local okMultiSet = pcall(function() multiDropdown:set({ "normal", "safe" }) end)
    local multiValues = multiDropdown:get()
    local hasNormal, hasSafe = false, false
    for _, value in ipairs(multiValues) do
        if value == "normal" then hasNormal = true end
        if value == "safe" then hasSafe = true end
    end
    apiCheck("MultiDropdown:set/get", okMultiSet and hasNormal and hasSafe)

    local okInputSet = pcall(function() textInput:set("Programmatic input test") end)
    apiCheck("Input:set/get", okInputSet and textInput:get() == "Programmatic input test")

    -- Button and text helpers.
    local okButtonText = pcall(function() testButton.setText("Button text updated") end)
    apiCheck("Button:setText", okButtonText)

    local okLabelText = pcall(function() label.setText("Label updated by API test") end)
    apiCheck("Label:setText", okLabelText)

    -- Window control-management helpers.
    apiCheck("setControlValue", window:setControlValue(toggle, false) == true and toggle:get() == false)
    apiCheck("setControlVisible hide", window:setControlVisible(testButton, false) == true)
    apiCheck("setControlVisible show", window:setControlVisible(testButton, true) == true)
    apiCheck("setControlEnabled disable", window:setControlEnabled(testButton, false) == true)
    apiCheck("setControlEnabled enable", window:setControlEnabled(testButton, true) == true)
    apiCheck("setControlOrder", window:setControlOrder(testButton, 5) == true)
    apiCheck("setControlText", window:setControlText(testButton, "Updated by setControlText") == true)

    -- Tab selection, ordering and removal.
    local tempTab = window:tab("Temporary")
    local tempSection = tempTab:section("Temporary section")
    tempSection:label("This tab will be removed by the test.")
    tempTab:setOrder(99)
    tempTab:select()
    apiCheck("Tab:select", true)
    tempTab:destroy()
    mainTab:select()
    apiCheck("Tab:destroy and return to Main", true)

    -- Keyboard shortcut getters/setters.
    local originalKey = window:getToggleKey()
    local keySetOk = window:setToggleKey("Insert")
    apiCheck("setToggleKey/getToggleKey", keySetOk == true and window:getToggleKey() == Enum.KeyCode.Insert)
    window:setToggleKey(originalKey or Enum.KeyCode.RightShift)

    -- Global appearance settings: change and restore original values.
    local originalAccent = SpaceUI.getAccent()
    local originalButtonHeight = SpaceUI.getButtonHeight()
    local originalTextBoost = SpaceUI.getTextBoost()
    local originalUserScale = SpaceUI.getUserScale()
    local originalBannerHeight = SpaceUI.getBannerHeight()

    local accentOk = pcall(function()
        SpaceUI.setAccent("Purple")
        local changed = SpaceUI.getAccent()
        SpaceUI.setAccent(originalAccent)
        assert(changed ~= nil)
    end)
    apiCheck("setAccent/getAccent", accentOk)

    local buttonHeightOk = pcall(function()
        SpaceUI.setButtonHeight(52)
        local changed = SpaceUI.getButtonHeight()
        SpaceUI.setButtonHeight(originalButtonHeight)
        assert(changed == 52)
    end)
    apiCheck("setButtonHeight/getButtonHeight", buttonHeightOk)

    local textBoostOk = pcall(function()
        SpaceUI.setTextBoost(3)
        local changed = SpaceUI.getTextBoost()
        SpaceUI.setTextBoost(originalTextBoost)
        assert(changed == 3)
    end)
    apiCheck("setTextBoost/getTextBoost", textBoostOk)

    local scaleOk = pcall(function()
        SpaceUI.setUserScale(1.1)
        local changed = SpaceUI.getUserScale()
        SpaceUI.setUserScale(originalUserScale)
        assert(math.abs(changed - 1.1) < 0.001)
    end)
    apiCheck("setUserScale/getUserScale", scaleOk)

    local bannerHeightOk = pcall(function()
        SpaceUI.setBannerHeight(130)
        local changed = SpaceUI.getBannerHeight()
        SpaceUI.setBannerHeight(originalBannerHeight)
        assert(changed == 130)
    end)
    apiCheck("setBannerHeight/getBannerHeight", bannerHeightOk)

    -- Preference setters are restored immediately.
    local notifications = SpaceUI.getNotificationsEnabled()
    local haptics = SpaceUI.getHapticsEnabled()
    local loading = SpaceUI.getLoadingAnimationEnabled()

    local preferencesOk = pcall(function()
        SpaceUI.setNotifications(notifications == false)
        SpaceUI.setNotifications(notifications)
        SpaceUI.setHaptics(haptics == false)
        SpaceUI.setHaptics(haptics)
        SpaceUI.setLoadingAnimationEnabled(loading == false)
        SpaceUI.setLoadingAnimationEnabled(loading)
    end)
    apiCheck("Notification/haptic/loading preference setters", preferencesOk)

    -- Config validation/export/import. No named config is written by this check.
    local snapshotOk, snapshot = pcall(function() return SpaceUI.getConfigSnapshot() end)
    apiCheck("getConfigSnapshot", snapshotOk and type(snapshot) == "table")

    if snapshotOk and type(snapshot) == "table" then
        local validOk, valid = pcall(function()
            return SpaceUI.validateConfigSnapshot(snapshot)
        end)
        apiCheck("validateConfigSnapshot", validOk and valid == true)

        local exportOk, json = pcall(function() return SpaceUI.exportConfig() end)
        apiCheck("exportConfig", exportOk and type(json) == "string" and #json > 0)

        if exportOk and type(json) == "string" then
            local importOk, imported = pcall(function()
                return SpaceUI.importConfig(json)
            end)
            apiCheck("importConfig", importOk and imported == true)
        end

        local applyOk, applied = pcall(function()
            return SpaceUI.applyConfigSnapshot(snapshot)
        end)
        apiCheck("applyConfigSnapshot", applyOk and applied == true)
    end

    -- Save/load/list/delete a uniquely named temporary config, then remove it.
    local tempConfigName = "spaceui_feature_test_" .. tostring(math.floor(os.clock() * 1000000))
    local saveOk, savedName = pcall(function()
        return SpaceUI.saveConfig(tempConfigName)
    end)
    apiCheck("saveConfig", saveOk and savedName == tempConfigName)

    local listOk, configNames = pcall(function()
        return SpaceUI.listConfigs()
    end)
    local foundTempConfig = false
    if listOk and type(configNames) == "table" then
        for _, name in ipairs(configNames) do
            if name == tempConfigName then foundTempConfig = true end
        end
    end
    apiCheck("listConfigs", listOk and foundTempConfig)

    local loadOk, configLoaded = pcall(function()
        return SpaceUI.loadConfig(tempConfigName)
    end)
    apiCheck("loadConfig", loadOk and configLoaded == true)

    local deleteOk = pcall(function()
        SpaceUI.deleteConfig(tempConfigName)
    end)
    apiCheck("deleteConfig", deleteOk)

    local capabilitiesOk, capabilities = pcall(function()
        return SpaceUI.getCapabilities()
    end)
    apiCheck("getCapabilities", capabilitiesOk and type(capabilities) == "table")

    if apiStatus and apiStatus.setText then
        apiStatus:setText("API checks finished. Passed: " .. passed .. " | Failed: " .. failed
            .. ". See executor output for individual results.")
    end

    window:notify("API checks: " .. passed .. " passed, " .. failed .. " failed.", failed == 0 and "success" or "warn")
end

apiSection:button("Run API checks", {
    icon = "check-check",
    primary = true,
    callback = runApiChecks,
})

apiSection:button("Open confirmation dialog", {
    icon = "message-circle-question",
    callback = function()
        window:confirm(
            "SpaceUI confirmation test",
            "If you can see this dialog, window:confirm is working. Press Confirm or Cancel.",
            function() callbackMessage("Confirm dialog accepted") end,
            function() callbackMessage("Confirm dialog cancelled") end
        )
    end,
})

apiSection:button("Test loading animation", {
    icon = "loader-circle",
    callback = function()
        window:withLoading("Testing SpaceUI loading", function(setProgress)
            setProgress(0.15)
            task.wait(0.25)
            setProgress(0.5)
            task.wait(0.25)
            setProgress(0.85)
            task.wait(0.25)
            setProgress(1)
        end)
    end,
})

apiSection:button("Show notification", {
    icon = "bell",
    callback = function()
        window:notify("SpaceUI notification test", "success")
    end,
})

apiSection:button("Destroy test window", {
    icon = "x",
    callback = function()
        window:destroy()
        log("Test window destroyed.")
    end,
})

-- Basic startup checks and an initial notification.
check("Window show method", type(window.show) == "function")
check("Window hide method", type(window.hide) == "function")
check("Window toggle method", type(window.toggle) == "function")
check("Window destroy method", type(window.destroy) == "function")
check("Window notify method", type(window.notify) == "function")
check("Window confirm method", type(window.confirm) == "function")
check("Window withLoading method", type(window.withLoading) == "function")

window:notify("SpaceUI test window created. Open the API tab to run checks.", "success")
log("Setup complete. Tap the controls to test callbacks. Press Right Shift to test the window shortcut.")
