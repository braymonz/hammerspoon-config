--- === WindowManager ===
---
--- A Rectangle Pro-style window manager with VIM keybindings.
---
--- Download: [https://github.com/YOUR_USERNAME/hammerspoon-config](https://github.com/YOUR_USERNAME/hammerspoon-config)

local obj = {}
obj.__index = obj

-- Metadata
obj.name = "WindowManager"
obj.version = "1.0"
obj.author = "Brayan"
obj.license = "MIT"

-- ============================================================================
-- CONFIGURATION DEFAULTS
-- ============================================================================

--- WindowManager.hyper
--- Variable
--- Modifier keys for all shortcuts. Default: {"cmd", "alt", "ctrl"}
obj.hyper = {"cmd", "alt", "ctrl"}

--- WindowManager.animationDuration
--- Variable
--- Window animation duration. 0 = instant. Default: 0
obj.animationDuration = 0

--- WindowManager.windowGap
--- Variable
--- Gap/padding around windows in pixels. Default: 0
obj.windowGap = 0

--- WindowManager.centerSize
--- Variable
--- Default size for centered windows. Default: { w = 0.7, h = 0.8 }
obj.centerSize = { w = 0.7, h = 0.8 }

--- WindowManager.sizeIncrement
--- Variable
--- Percentage to grow/shrink windows. Default: 0.1
obj.sizeIncrement = 0.1

--- WindowManager.keys
--- Variable
--- Keybinding configuration table
obj.keys = {
    -- Halves (VIM-style HJKL)
    leftHalf     = "H",
    rightHalf    = "L",
    topHalf      = "K",
    bottomHalf   = "J",
    
    -- Quarters
    topLeft      = "Y",
    topRight     = "U",
    bottomLeft   = "B",
    bottomRight  = "N",
    
    -- Thirds
    leftThird    = "D",
    centerThird  = "F",
    rightThird   = "G",
    leftTwoThirds  = "E",
    rightTwoThirds = "T",
    
    -- Sizing
    maximize     = "Return",
    center       = "C",
    smaller      = "-",
    larger       = "=",
    
    -- Screen movement
    leftScreen   = "[",
    rightScreen  = "]",
    nextScreen   = "O",
}

-- ============================================================================
-- INTERNAL STATE
-- ============================================================================

local hotkeys = {}

-- ============================================================================
-- HELPER FUNCTIONS
-- ============================================================================

local function getWindow()
    return hs.window.focusedWindow()
end

local function getScreenFrame(win, gap)
    local screen = win:screen()
    local frame = screen:frame()
    return {
        x = frame.x + gap,
        y = frame.y + gap,
        w = frame.w - (gap * 2),
        h = frame.h - (gap * 2)
    }
end

-- ============================================================================
-- WINDOW ACTIONS
-- ============================================================================

--- WindowManager:moveWindow(x, y, w, h)
--- Method
--- Move the focused window to a position defined by percentages (0-1)
function obj:moveWindow(x, y, w, h)
    local win = getWindow()
    if not win then return end
    local f = getScreenFrame(win, self.windowGap)
    win:setFrame(hs.geometry.rect(
        f.x + (f.w * x),
        f.y + (f.h * y),
        f.w * w,
        f.h * h
    ))
end

--- WindowManager:moveToScreen(direction)
--- Method
--- Move window to another screen. direction: "west", "east", or "next"
function obj:moveToScreen(direction)
    local win = getWindow()
    if not win then return end
    local screen
    if direction == "west" then
        screen = win:screen():toWest()
    elseif direction == "east" then
        screen = win:screen():toEast()
    else
        screen = win:screen():next()
    end
    if screen then
        win:moveToScreen(screen, true, true)
    end
end

--- WindowManager:resizeWindow(delta)
--- Method
--- Resize window by percentage. Positive = grow, negative = shrink.
function obj:resizeWindow(delta)
    local win = getWindow()
    if not win then return end
    local frame = win:frame()
    local screen = win:screen():frame()
    local newW = math.max(100, math.min(frame.w + (screen.w * delta), screen.w))
    local newH = math.max(100, math.min(frame.h + (screen.h * delta), screen.h))
    local newX = math.max(screen.x, math.min(frame.x - (screen.w * delta / 2), screen.x + screen.w - newW))
    local newY = math.max(screen.y, math.min(frame.y - (screen.h * delta / 2), screen.y + screen.h - newH))
    win:setFrame(hs.geometry.rect(newX, newY, newW, newH))
end

-- ============================================================================
-- POSITION PRESETS
-- ============================================================================

local function createPositions(self)
    return {
        leftHalf       = function() self:moveWindow(0, 0, 0.5, 1) end,
        rightHalf      = function() self:moveWindow(0.5, 0, 0.5, 1) end,
        topHalf        = function() self:moveWindow(0, 0, 1, 0.5) end,
        bottomHalf     = function() self:moveWindow(0, 0.5, 1, 0.5) end,
        topLeft        = function() self:moveWindow(0, 0, 0.5, 0.5) end,
        topRight       = function() self:moveWindow(0.5, 0, 0.5, 0.5) end,
        bottomLeft     = function() self:moveWindow(0, 0.5, 0.5, 0.5) end,
        bottomRight    = function() self:moveWindow(0.5, 0.5, 0.5, 0.5) end,
        leftThird      = function() self:moveWindow(0, 0, 1/3, 1) end,
        centerThird    = function() self:moveWindow(1/3, 0, 1/3, 1) end,
        rightThird     = function() self:moveWindow(2/3, 0, 1/3, 1) end,
        leftTwoThirds  = function() self:moveWindow(0, 0, 2/3, 1) end,
        rightTwoThirds = function() self:moveWindow(1/3, 0, 2/3, 1) end,
        maximize       = function() self:moveWindow(0, 0, 1, 1) end,
        center         = function()
            local w, h = self.centerSize.w, self.centerSize.h
            self:moveWindow((1-w)/2, (1-h)/2, w, h)
        end,
        smaller        = function() self:resizeWindow(-self.sizeIncrement) end,
        larger         = function() self:resizeWindow(self.sizeIncrement) end,
        leftScreen     = function() self:moveToScreen("west") end,
        rightScreen    = function() self:moveToScreen("east") end,
        nextScreen     = function() self:moveToScreen("next") end,
    }
end

-- ============================================================================
-- LIFECYCLE
-- ============================================================================

--- WindowManager:start()
--- Method
--- Start the WindowManager and bind all hotkeys
function obj:start()
    hs.window.animationDuration = self.animationDuration
    
    local positions = createPositions(self)
    
    for action, key in pairs(self.keys) do
        if positions[action] then
            local hk = hs.hotkey.bind(self.hyper, key, positions[action])
            table.insert(hotkeys, hk)
        end
    end
    
    return self
end

--- WindowManager:stop()
--- Method
--- Stop the WindowManager and unbind all hotkeys
function obj:stop()
    for _, hk in ipairs(hotkeys) do
        hk:delete()
    end
    hotkeys = {}
    return self
end

--- WindowManager:bindHotkeys(mapping)
--- Method
--- Bind hotkeys using a mapping table (Spoon standard)
function obj:bindHotkeys(mapping)
    local positions = createPositions(self)
    for action, keyspec in pairs(mapping) do
        if positions[action] then
            local hk = hs.hotkey.bind(keyspec[1], keyspec[2], positions[action])
            table.insert(hotkeys, hk)
        end
    end
    return self
end

return obj
