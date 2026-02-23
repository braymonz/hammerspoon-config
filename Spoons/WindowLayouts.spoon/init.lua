--- === WindowLayouts ===
---
--- Manages named window layouts — positions multiple apps on specific monitors
--- with a single hotkey. Register as many layouts as you need.
---
--- Download: [https://github.com/YOUR_USERNAME/hammerspoon-config](https://github.com/YOUR_USERNAME/hammerspoon-config)

local obj = {}
obj.__index = obj

-- Metadata
obj.name = "WindowLayouts"
obj.version = "2.0"
obj.author = "Brayan"
obj.license = "MIT"

-- ============================================================================
-- CONFIGURATION
-- ============================================================================

--- WindowLayouts.hyper
--- Variable
--- Default modifier keys for layout hotkeys. Default: {"cmd", "alt", "ctrl"}
obj.hyper = {"cmd", "alt", "ctrl"}

--- WindowLayouts.launchDelay
--- Variable
--- Seconds to wait after launching apps before positioning. Default: 1.0
obj.launchDelay = 1.0

--- WindowLayouts.layouts
--- Variable
--- Table of named layouts. Each layout has the structure:
---   {
---     hotkey  = "M",              -- Key to trigger (uses obj.hyper as modifier)
---     monitor = "Monitor Name",   -- Target monitor name
---     apps    = {                  -- List of apps in this layout
---       {
---         name       = "Live",                   -- Process name (what HS sees)
---         launchName = "Ableton Live 12 Suite",  -- Name for launching (optional)
---         position   = { x = 0, y = 0, w = 1, h = 0.87 },
---         activate   = false,                    -- Bring to front? (optional)
---       },
---     },
---   }
obj.layouts = {}

-- ============================================================================
-- INTERNAL STATE
-- ============================================================================

local boundHotkeys = {}

-- ============================================================================
-- HELPER FUNCTIONS
-- ============================================================================

local function findMonitor(name)
    for _, screen in ipairs(hs.screen.allScreens()) do
        if screen:name() == name then
            return screen
        end
    end
    return nil
end

local function findApp(processName)
    -- Use Hammerspoon's built-in finder (matches name, bundleID, or path)
    return hs.application.find(processName, true)  -- true = exact match
end

local function positionApp(app, monitor, position)
    if not app then return end
    local f = monitor:frame()  -- usable area (excludes menu bar)
    local frame = hs.geometry.rect(
        f.x + (f.w * position.x),
        f.y + (f.h * position.y),
        f.w * position.w,
        f.h * position.h
    )
    for _, win in ipairs(app:allWindows()) do
        win:setFrame(frame)
    end
end

-- ============================================================================
-- MAIN FUNCTIONS
-- ============================================================================

--- WindowLayouts:applyLayout(name)
--- Method
--- Apply a named layout. Positions all apps on the target monitor.
---
--- Parameters:
---  * name - The layout name (key in self.layouts)
function obj:applyLayout(name)
    local layout = self.layouts[name]
    if not layout then
        hs.alert.show("Layout not found: " .. name)
        return self
    end

    local monitor = findMonitor(layout.monitor)
    if not monitor then
        hs.alert.show("Monitor not found: " .. layout.monitor)
        return self
    end

    for _, entry in ipairs(layout.apps) do
        local app = findApp(entry.name)
        if app then
            -- Always activate to ensure windows are available
            app:activate()
            positionApp(app, monitor, entry.position)
        end
    end

    return self
end

--- WindowLayouts:launchAndApply(name)
--- Method
--- Launch all apps in a layout (if not running) then apply positions.
---
--- Parameters:
---  * name - The layout name (key in self.layouts)
function obj:launchAndApply(name)
    local layout = self.layouts[name]
    if not layout then
        hs.alert.show("Layout not found: " .. name)
        return self
    end

    -- Check if any app needs launching
    local needsLaunch = false
    for _, entry in ipairs(layout.apps) do
        if not findApp(entry.name) then
            needsLaunch = true
            local launchName = entry.launchName or entry.name
            -- open() won't create duplicates unlike launchOrFocus
            hs.application.open(launchName)
        end
    end

    if needsLaunch then
        hs.timer.doAfter(self.launchDelay, function()
            self:applyLayout(name)
        end)
    else
        self:applyLayout(name)
    end

    return self
end

-- ============================================================================
-- LIFECYCLE
-- ============================================================================

--- WindowLayouts:start()
--- Method
--- Bind hotkeys for all registered layouts.
function obj:start()
    for name, layout in pairs(self.layouts) do
        if layout.hotkey then
            local hk = hs.hotkey.bind(self.hyper, layout.hotkey, function()
                self:launchAndApply(name)
            end)
            table.insert(boundHotkeys, hk)
        end
    end
    return self
end

--- WindowLayouts:stop()
--- Method
--- Unbind all hotkeys.
function obj:stop()
    for _, hk in ipairs(boundHotkeys) do
        hk:delete()
    end
    boundHotkeys = {}
    return self
end

return obj
